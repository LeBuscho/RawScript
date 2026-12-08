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

    local name = string.lower(part.Name)

    return string.find(name, "wheel") ~= nil
        or string.find(name, "tire") ~= nil
        or string.find(name, "rad") ~= nil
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
local vehicleFlySpeed = 80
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
local vehicleFlyConn = nil
local vehicleSpinConn = nil
local vehicleFollowConn = nil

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

local function getAimedVehicleDirect()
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

    local current = result.Instance

    while current and current ~= workspace do
        if current:IsA("Model") then
            local seat = current:FindFirstChildWhichIsA("VehicleSeat", true)
                or current:FindFirstChildWhichIsA("Seat", true)

            local hasWheels = false

            for _, part in ipairs(current:GetDescendants()) do
                if isWheelPart(part) then
                    hasWheels = true
                    break
                end
            end

            if seat or hasWheels then
                return current
            end
        end

        current = current.Parent
    end

    return nil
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
            root.CustomPhysicalProperties = PhysicalProperties.new(
                massDensity, 0.7, 0.3, 100, 100
            )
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
            root.CustomPhysicalProperties = PhysicalProperties.new(
                heavyBodyDensity, 0.7, 0.3, 100, 100
            )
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
    local vehicle = getVehicle()

    if not vehicle then
        notify("Vehicle Fly", "Du sitzt in keinem Auto")
        return
    end

    vehicleFlyOn = true

    vehicleFlyConn = RunService.RenderStepped:Connect(function(dt)
        if not vehicleFlyOn then
            return
        end

        local seat = getSeat()

        if not seat then
            stopVehicleFly()
            return
        end

        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)
        local camera = getCamera()

        if not movePart or not camera then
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

        local speed = vehicleFlySpeed

        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            speed = vehicleFlySpeed * 2
        end

        pcall(function()
            if move.Magnitude > 0 then
                movePart.AssemblyLinearVelocity = move.Unit * speed
            else
                movePart.AssemblyLinearVelocity = Vector3.zero
            end

            movePart.AssemblyAngularVelocity = Vector3.zero
        end)
    end)

    notify("Vehicle Fly", "An | WASD + Space/Strg | Shift = 2x", 3)
end

stopVehicleFly = function()
    vehicleFlyOn = false

    if vehicleFlyConn then
        vehicleFlyConn:Disconnect()
        vehicleFlyConn = nil
    end

    local vehicle = getVehicle()

    if vehicle then
        zeroVel(vehicle)
    end
end

local function startVehicleSpin()
    vehicleSpinOn = true

    vehicleSpinConn = RunService.Heartbeat:Connect(function()
        if not vehicleSpinOn then
            return
        end

        local vehicle = getVehicle()

        if not vehicle then
            return
        end

        local movePart = getMovePart(vehicle)

        if movePart then
            pcall(function()
                movePart.AssemblyAngularVelocity = Vector3.new(0, vehicleSpinSpeed, 0)
            end)
        end
    end)
end

local function stopVehicleSpin()
    vehicleSpinOn = false

    if vehicleSpinConn then
        vehicleSpinConn:Disconnect()
        vehicleSpinConn = nil
    end

    local vehicle = getVehicle()

    if vehicle then
        zeroVel(vehicle)
    end
end

local function startVehicleFollow()
    vehicleFollowOn = true

    vehicleFollowConn = RunService.Heartbeat:Connect(function()
        if not vehicleFollowOn then
            return
        end

        local vehicle = getVehicle()

        if not vehicle then
            return
        end

        local target = Players:FindFirstChild(selectedPlayer)

        if not target or not target.Character then
            return
        end

        local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
        local movePart = getMovePart(vehicle)

        if not targetRoot or not movePart then
            return
        end

        local direction = (targetRoot.Position - movePart.Position)
        local distance = direction.Magnitude

        pcall(function()
            if distance > 5 then
                movePart.AssemblyLinearVelocity = direction.Unit * vehicleFlySpeed
            else
                movePart.AssemblyLinearVelocity = Vector3.zero
            end
        end)
    end)
end

local function stopVehicleFollow()
    vehicleFollowOn = false

    if vehicleFollowConn then
        vehicleFollowConn:Disconnect()
        vehicleFollowConn = nil
    end
end

local function setVehicleTrans(alpha)
    local vehicle = getVehicle()

    if not vehicle then
        return
    end

    for _, part in ipairs(vehicle:GetDescendants()) do
        if part:IsA("BasePart") then
            pcall(function()
                part.Transparency = alpha
            end)
        end
    end
end

local function setCharTrans(alpha)
    local char = getChar()

    if not char then
        return
    end

    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") or part:IsA("Decal") then
            pcall(function()
                part.Transparency = alpha
            end)
        end
    end
end

local function applyFullbright()
    Lighting.Brightness = 3
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000
    Lighting.GlobalShadows = false
    Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
end

local function loadFly2()
    task.spawn(function()
        local ok, err = pcall(function()
            loadstring(game:HttpGet("https://gistpad.com/raw/fly2-by-coolstudios"))()
        end)

        if ok then
            notify("Loader", "Fly2 geladen")
        else
            notify("Loader", "Fehler: " .. tostring(err))
        end
    end)
end

local function breakAllJoints(vehicle)
    local count = 0

    for _, part in ipairs(vehicle:GetDescendants()) do
        if part:IsA("JointInstance") or part:IsA("Weld") or part:IsA("Motor6D") then
            pcall(function()
                part:Destroy()
                count += 1
            end)
        end
    end

    return count
end

local function removeWheels(vehicle)
    local count = 0

    for _, part in ipairs(vehicle:GetDescendants()) do
        if isWheelPart(part) then
            pcall(function()
                for _, joint in ipairs(part:GetJoints()) do
                    joint:Destroy()
                end

                count += 1
            end)
        end
    end

    return count
end

local function killEngine(vehicle)
    for _, seat in ipairs(vehicle:GetDescendants()) do
        if seat:IsA("VehicleSeat") then
            pcall(function()
                seat.Disabled = true
                seat.MaxSpeed = 0
                seat.Torque = 0
            end)

            return true
        end
    end

    return false
end

local function repairEngine(vehicle)
    for _, seat in ipairs(vehicle:GetDescendants()) do
        if seat:IsA("VehicleSeat") then
            pcall(function()
                seat.Disabled = false
                seat.MaxSpeed = 100
                seat.Torque = 100
            end)

            return true
        end
    end

    return false
end

local function applyDestroyMethod(vehicle)
    if not vehicle then
        return false
    end

    return pcall(function()
        breakAllJoints(vehicle)
    end)
end

local function trollSpinStart()
    trollSpin = true

    trollSpinConn = RunService.Heartbeat:Connect(function()
        if not trollSpin then
            return
        end

        local root = getRoot()

        if root then
            pcall(function()
                root.AssemblyAngularVelocity = Vector3.new(0, trollSpinSpeed, 0)
            end)
        end
    end)
end

local function trollSpinStop()
    trollSpin = false

    if trollSpinConn then
        trollSpinConn:Disconnect()
        trollSpinConn = nil
    end

    local root = getRoot()

    if root then
        root.AssemblyAngularVelocity = Vector3.zero
    end
end

local function trollSpinRandom()
    local root = getRoot()

    if root then
        pcall(function()
            root.AssemblyAngularVelocity = Vector3.new(
                math.random(-50, 50),
                math.random(-50, 50),
                math.random(-50, 50)
            )
        end)
    end
end

local function trollFlyToggle(on)
    trollFly = on

    if on then
        trollFlyConn = RunService.RenderStepped:Connect(function()
            if not trollFly then
                return
            end

            local root = getRoot()
            local camera = getCamera()

            if not root or not camera then
                return
            end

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

            pcall(function()
                if move.Magnitude > 0 then
                    root.AssemblyLinearVelocity = move.Unit * trollFlySpeed
                else
                    root.AssemblyLinearVelocity = Vector3.zero
                end
            end)
        end)
    else
        if trollFlyConn then
            trollFlyConn:Disconnect()
            trollFlyConn = nil
        end
    end
end

local function toggleInvisibility()
    trollInvisible = not trollInvisible

    if trollInvisible then
        setCharTrans(1)
    else
        setCharTrans(0)
    end
end

local function ramGetOwnership(movePart)
    local ok, owner = pcall(function()
        return movePart:GetNetworkOwner()
    end)

    if not ok then
        return "unbekannt"
    end

    if owner == nil then
        return "server"
    end

    if owner == LocalPlayer then
        return "du"
    end

    return owner.Name
end

local function ramCore(targetPart)
    task.spawn(function()
        if ramRunning then
            notify("Rammen", "Läuft schon")
            return
        end

        local vehicle = getVehicle()
        local hum = getHum()
        local seat = getSeat()

        if not vehicle or not hum or not seat then
            notify("Rammen", "Du musst in deinem Auto sitzen")
            return
        end

        if not targetPart or not targetPart.Parent then
            notify("Rammen", "Ziel ungültig")
            return
        end

        local movePart = getMovePart(vehicle)

        if not movePart then
            notify("Rammen", "Kein Auto-Part gefunden")
            return
        end

        local owner = ramGetOwnership(movePart)

        if owner ~= "du" and owner ~= "unbekannt" then
            notify("Rammen", "Achtung: Ownership bei " .. owner .. " | evtl. nur lokal sichtbar")
        end

        ramRunning = true

        local startCF = movePart.CFrame
        local returnPos = startCF.Position
        local savedCollide = {}

        for _, part in ipairs(vehicle:GetDescendants()) do
            if part:IsA("BasePart") then
                savedCollide[part] = part.CanCollide
                part.CanCollide = false
            end
        end

        local startTime = os.clock()
        local phase = "gleiten"
        local spinUntil = 0
        local useMode = ramMode
        local modeChecked = false
        local lastPos = movePart.Position
        local lastCheck = os.clock()

        local function applyGlide(direction)
            if useMode == "PivotTo" then
                local step = math.min(ramSpeed * 0.016, direction.Magnitude)
                vehicle:PivotTo(
                    CFrame.new(movePart.Position + direction.Unit * step)
                    * CFrame.lookAt(movePart.Position, targetPart.Position)
                )
                movePart.AssemblyLinearVelocity = Vector3.zero
                movePart.AssemblyAngularVelocity = Vector3.zero
            else
                movePart.AssemblyLinearVelocity = direction.Unit * ramSpeed
                movePart.AssemblyAngularVelocity = Vector3.zero
            end
        end

        while ramRunning do
            if not vehicle.Parent or not seat.Parent then
                break
            end

            if hum.SeatPart ~= seat then
                break
            end

            if not targetPart.Parent then
                break
            end

            if os.clock() - startTime > ramTimeout then
                break
            end

            local direction = targetPart.Position - movePart.Position

            if phase == "gleiten" then
                if direction.Magnitude <= ramArriveRange then
                    phase = "drehen"
                    spinUntil = os.clock() + ramSpinTime

                    pcall(function()
                        movePart.AssemblyLinearVelocity = Vector3.zero
                        movePart.AssemblyAngularVelocity = Vector3.zero
                    end)
                else
                    pcall(function()
                        applyGlide(direction)
                    end)

                    if os.clock() - lastCheck >= 1 then
                        local moved = (movePart.Position - lastPos).Magnitude
                        lastPos = movePart.Position
                        lastCheck = os.clock()

                        if not modeChecked and useMode == "Auto" then
                            modeChecked = true

                            if moved < ramSpeed * 0.3 then
                                useMode = "PivotTo"
                                ramLastMode = "PivotTo (Auto-Umschaltung)"
                                notify("Rammen", "Velocity wirkt nicht | schalte auf PivotTo um")
                            else
                                ramLastMode = "Velocity (Auto)"
                            end
                        end
                    end
                end
            elseif phase == "drehen" then
                pcall(function()
                    movePart.AssemblyLinearVelocity = Vector3.zero

                    if useMode == "PivotTo" then
                        vehicle:PivotTo(
                            movePart.CFrame * CFrame.Angles(0, math.rad(ramSpinSpeed) * 0.016, 0)
                        )
                    else
                        movePart.AssemblyAngularVelocity = Vector3.new(0, ramSpinSpeed, 0)
                    end
                end)

                if os.clock() >= spinUntil then
                    phase = "zurück"

                    pcall(function()
                        movePart.AssemblyAngularVelocity = Vector3.zero
                    end)
                end
            else
                break
            end

            task.wait()
        end

        if vehicle.Parent and movePart.Parent and seat.Parent then
            zeroVel(vehicle)

            pcall(function()
                vehicle:PivotTo(
                    CFrame.new(returnPos + Vector3.new(0, 3, 0))
                    * CFrame.Angles(0, select(2, startCF:ToOrientation()), 0)
                )
            end)

            for part, state in pairs(savedCollide) do
                if part.Parent then
                    pcall(function()
                        part.CanCollide = state
                    end)
                end
            end

            task.wait(0.1)

            if ramReenterOn then
                pcall(function()
                    seat:Sit(hum)
                end)
            else
                pcall(function()
                    hum.Sit = false
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end)
            end

            notify("Rammen", "Fertig | Modus: " .. ramLastMode)
        else
            notify("Rammen", "Abgebrochen | Auto weg oder du bist raus")
        end

        ramRunning = false
        aimLab.Text = ""
    end)
end

local function ramTargetPlayer()
    local target = Players:FindFirstChild(selectedPlayer)

    if not target or not target.Character then
        notify("Rammen", "Kein Spieler gewählt")
        return
    end

    local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")

    if not targetRoot then
        notify("Rammen", "Ziel hat kein Character")
        return
    end

    ramCore(targetRoot)
end

local function ramTargetAimed()
    local targetVehicle = getAimedVehicleDirect()

    if not targetVehicle then
        notify("Rammen", "Kein Fahrzeug im Fadenkreuz")
        return
    end

    if targetVehicle == getVehicle() then
        notify("Rammen", "Das ist dein eigenes Auto")
        return
    end

    local targetPart = getMovePart(targetVehicle)

    if not targetPart then
        notify("Rammen", "Ziel hat kein Part")
        return
    end

    ramCore(targetPart)
end

local function ramCancel()
    ramRunning = false
    notify("Rammen", "Abbruch angefordert")
end

local function tpToOwnCar()
    local root = getRoot()
    local vehicle = getOwnVehicle()

    if not root then
        notify("Auto TP", "Kein Character")
        return
    end

    if not vehicle then
        notify("Auto TP", "Kein Auto gefunden | erst mal in ein Auto setzen")
        return
    end

    local movePart = getMovePart(vehicle)

    if movePart then
        root.CFrame = movePart.CFrame * CFrame.new(0, 5, -8)
        zeroVel(root.Parent)
        notify("Auto TP", "Du bist bei deinem Auto")
    end
end

local function tpOwnCarToMe()
    local root = getRoot()
    local vehicle = getOwnVehicle()

    if not root then
        notify("Auto TP", "Kein Character")
        return
    end

    if not vehicle then
        notify("Auto TP", "Kein Auto gefunden | erst mal in ein Auto setzen")
        return
    end

    local movePart = getMovePart(vehicle)

    if movePart then
        pcall(function()
            vehicle:PivotTo(
                root.CFrame * CFrame.new(0, 2, -10)
                * CFrame.Angles(0, select(2, root.CFrame:ToOrientation()), 0)
            )
        end)

        zeroVel(vehicle)
        notify("Auto TP", "Dein Auto ist bei dir")
    end
end

local function createPlayerEsp(player)
    local char = player.Character

    if not char then
        return nil
    end

    local head = char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart")

    if not head then
        return nil
    end

    local highlight = Instance.new("Highlight")
    highlight.Name = "PlayerESP"
    highlight.Adornee = char
    highlight.FillColor = Color3.fromRGB(140, 90, 255)
    highlight.FillTransparency = 0.7
    highlight.OutlineTransparency = 0
    highlight.Parent = espFolder

    local gui = Instance.new("BillboardGui")
    gui.Name = "UniTurboNameTag"
    gui.Adornee = head
    gui.Size = UDim2.new(0, 200, 0, 60)
    gui.StudsOffset = Vector3.new(0, 2.5, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 500
    gui.Parent = head

    local displayName = Instance.new("TextLabel")
    displayName.Name = "AnzeigeName"
    displayName.BackgroundTransparency = 1
    displayName.Size = UDim2.new(1, 0, 0.5, 0)
    displayName.Position = UDim2.new(0, 0, 0, 0)
    displayName.Font = Enum.Font.GothamBold
    displayName.TextSize = 16
    displayName.TextColor3 = Color3.fromRGB(220, 220, 220)
    displayName.TextStrokeTransparency = 0.4
    displayName.Text = player.DisplayName
    displayName.Parent = gui

    local userName = Instance.new("TextLabel")
    userName.Name = "UserName"
    userName.BackgroundTransparency = 1
    userName.Size = UDim2.new(1, 0, 0.5, 0)
    userName.Position = UDim2.new(0, 0, 0.5, 0)
    userName.Font = Enum.Font.Gotham
    userName.TextSize = 13
    userName.TextColor3 = Color3.fromRGB(110, 110, 110)
    userName.TextStrokeTransparency = 0.6
    userName.Text = "@" .. player.Name
    userName.Parent = gui

    return {
        Highlight = highlight,
        Tag = gui
    }
end

InfoTab:CreateParagraph({
    Title = "Universal Turbo v8.4.1",
    Content = "Universal Script | Hotkeys: C Objekte schieben | V WalkFly | M Masse | N Anti Überfahren | X Panik-Stop | L Fly2 | B Rammen | K Zerstören | F Boost | G Bremse | H Auto zu dir | Shift+P Freecam | Anti NetworkPause an"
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
    Name = "Anti NetworkPause (Game-Paused-Fix)",
    CurrentValue = true,

    Callback = function(value)
        antiNetPause = value
    end
})

SchutzTab:CreateToggle({
    Name = "Anti Überfahren",
    CurrentValue = false,

    Callback = function(value)
        antiRunOverOn = value
    end
})

SchutzTab:CreateSlider({
    Name = "Anti Überfahren Radius",
    Range = {10, 100},
    Increment = 1,
    CurrentValue = 30,

    Callback = function(value)
        antiRunOverRange = value
    end
})

SchutzTab:CreateToggle({
    Name = "Autos wegstoßen bei Berührung",
    CurrentValue = false,

    Callback = function(value)
        launchCarsOnTouch = value
    end
})

SchutzTab:CreateSlider({
    Name = "Wegstoß-Power",
    Range = {100, 5000},
    Increment = 50,
    CurrentValue = 800,

    Callback = function(value)
        launchPower = value
    end
})

SchutzTab:CreateToggle({
    Name = "Schwerer Körper",
    CurrentValue = false,

    Callback = function(value)
        heavyBodyOn = value
        applyHeavyBody(value)
    end
})

SchutzTab:CreateSlider({
    Name = "Körper-Dichte",
    Range = {10, 1000},
    Increment = 10,
    CurrentValue = 100,

    Callback = function(value)
        heavyBodyDensity = value

        if heavyBodyOn then
            applyHeavyBody(true)
        end
    end
})

SchutzTab:CreateButton({
    Name = "PANIK: Alle Autos in Nähe stoppen",
    Callback = function()
        stopNearbyCars()
        notify("Panik", "Alle Autos in Nähe gestoppt")
    end
})

SchutzTab:CreateButton({
    Name = "PANIK: Alle Autos in Nähe wegstoßen",
    Callback = function()
        local root = getRoot()

        if not root then
            return
        end

        for _, vehicle in ipairs(getAllVehicles()) do
            local movePart = getMovePart(vehicle)

            if movePart then
                local direction = (movePart.Position - root.Position)

                if direction.Magnitude <= antiRunOverRange and direction.Magnitude > 0.1 then
                    pcall(function()
                        movePart.AssemblyLinearVelocity = direction.Unit * launchPower
                    end)
                end
            end
        end

        notify("Panik", "Alle Autos in Nähe weggestoßen")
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
    Range = {16, 500},
    Increment = 1,
    CurrentValue = 16,

    Callback = function(value)
        currentSpeed = value
    end
})

MoveTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,

    Callback = function(value)
        noclipOn = value

        if noclipConn then
            noclipConn:Disconnect()
            noclipConn = nil
        end

        if value then
            noclipConn = RunService.Stepped:Connect(function()
                local char = getChar()

                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        end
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
    Name = "Click TP",
    CurrentValue = false,

    Callback = function(value)
        clickFootTP = value
    end
})

MoveTab:CreateParagraph({
    Title = "WalkFly",
    Content = "Fliegen mit WASD + Space/Strg, Shift = 2x Speed. Hotkey: V"
})

MoveTab:CreateToggle({
    Name = "WalkFly",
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
    Range = {10, 500},
    Increment = 5,
    CurrentValue = 60,

    Callback = function(value)
        walkFlySpeed = value
    end
})

MoveTab:CreateToggle({
    Name = "Sanfte Beschleunigung",
    CurrentValue = true,

    Callback = function(value)
        accelOn = value
    end
})

MoveTab:CreateSlider({
    Name = "Beschleunigungs-Faktor",
    Range = {2, 30},
    Increment = 1,
    CurrentValue = 8,

    Callback = function(value)
        accelFactor = value
    end
})

KraftTab:CreateParagraph({
    Title = "Masse",
    Content = "Erhöht deine Dichte, sodass du schwere Dinge schieben kannst. Hotkey: M"
})

KraftTab:CreateToggle({
    Name = "Masse an",
    CurrentValue = false,

    Callback = function(value)
        massOn = value
        applyMass(value)
    end
})

KraftTab:CreateSlider({
    Name = "Dichte",
    Range = {1, 200},
    Increment = 1,
    CurrentValue = 20,

    Callback = function(value)
        massDensity = value

        if massOn then
            applyMass(true)
        end
    end
})

FahrzeugTab:CreateParagraph({
    Title = "Auto TP",
    Content = "Der Script merkt sich dein letztes Auto. Du kannst dich zu deinem Auto TPen oder dein Auto zu dir holen, auch wenn du nicht drin sitzt. Hotkey H = Auto zu dir."
})

FahrzeugTab:CreateButton({
    Name = "Du TP zu deinem Auto",
    Callback = tpToOwnCar
})

FahrzeugTab:CreateButton({
    Name = "Dein Auto zu dir TP",
    Callback = tpOwnCarToMe
})

FahrzeugTab:CreateButton({
    Name = "Dein Auto zu dir TP (Tween)",
    Callback = function()
        local root = getRoot()
        local vehicle = getOwnVehicle()

        if root and vehicle then
            tweenObject(
                vehicle,
                root.CFrame * CFrame.new(0, 2, -10)
            )
        else
            notify("Auto TP", "Kein Auto gefunden")
        end
    end
})

FahrzeugTab:CreateParagraph({
    Title = "Vehicle Fly",
    Content = "Steig in ein Auto und flieg mit WASD + Space/Strg. Shift = 2x. Nur echt sichtbar, solange du im Auto sitzt."
})

FahrzeugTab:CreateToggle({
    Name = "Vehicle Fly",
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
    Name = "Vehicle Fly Speed",
    Range = {10, 500},
    Increment = 5,
    CurrentValue = 80,

    Callback = function(value)
        vehicleFlySpeed = value
    end
})

FahrzeugTab:CreateToggle({
    Name = "Vehicle Noclip",
    CurrentValue = false,

    Callback = function(value)
        vehicleNoclipOn = value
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
    Range = {2, 50},
    Increment = 1,
    CurrentValue = 6,

    Callback = function(value)
        vehicleHoverHeight = value
    end
})

FahrzeugTab:CreateToggle({
    Name = "Vehicle Spin",
    CurrentValue = false,

    Callback = function(value)
        if value then
            startVehicleSpin()
        else
            stopVehicleSpin()
        end
    end
})

FahrzeugTab:CreateSlider({
    Name = "Spin Speed",
    Range = {10, 1000},
    Increment = 10,
    CurrentValue = 120,

    Callback = function(value)
        vehicleSpinSpeed = value
    end
})

FahrzeugTab:CreateToggle({
    Name = "Auto folgt Spieler",
    CurrentValue = false,

    Callback = function(value)
        if value then
            startVehicleFollow()
        else
            stopVehicleFollow()
        end
    end
})

FahrzeugTab:CreateSlider({
    Name = "Seat MaxSpeed",
    Range = {10, 500},
    Increment = 5,
    CurrentValue = 200,

    Callback = function(value)
        seatMaxSpeed = value

        local vehicle = getVehicle()

        if vehicle then
            for _, seat in ipairs(vehicle:GetDescendants()) do
                if seat:IsA("VehicleSeat") then
                    pcall(function()
                        seat.MaxSpeed = value
                    end)
                end
            end
        end
    end
})

FahrzeugTab:CreateSlider({
    Name = "Seat Torque",
    Range = {10, 1000},
    Increment = 5,
    CurrentValue = 200,

    Callback = function(value)
        seatTorque = value

        local vehicle = getVehicle()

        if vehicle then
            for _, seat in ipairs(vehicle:GetDescendants()) do
                if seat:IsA("VehicleSeat") then
                    pcall(function()
                        seat.Torque = value
                    end)
                end
            end
        end
    end
})

FahrzeugTab:CreateToggle({
    Name = "Vehicle Masse",
    CurrentValue = false,

    Callback = function(value)
        vehicleMassOn = value

        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)

        if movePart then
            pcall(function()
                if value then
                    movePart.CustomPhysicalProperties = PhysicalProperties.new(
                        vehicleMassDensity, 0.7, 0.3, 100, 100
                    )
                else
                    movePart.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5, 1, 1)
                end
            end)
        end
    end
})

FahrzeugTab:CreateSlider({
    Name = "Vehicle Dichte",
    Range = {1, 500},
    Increment = 5,
    CurrentValue = 50,

    Callback = function(value)
        vehicleMassDensity = value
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
    Name = "Boost Power",
    Range = {50, 2000},
    Increment = 10,
    CurrentValue = 300,

    Callback = function(value)
        vehicleBoostPower = value
    end
})

FahrzeugTab:CreateButton({
    Name = "Boost (F)",
    Callback = function()
        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)
        local camera = getCamera()

        if movePart and camera then
            pcall(function()
                movePart.AssemblyLinearVelocity =
                    camera.CFrame.LookVector * vehicleBoostPower
            end)
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Bremse (G)",
    Callback = function()
        local vehicle = getVehicle()

        if vehicle then
            zeroVel(vehicle)
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Auto entflippen",
    Callback = function()
        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)

        if movePart then
            local pos = movePart.Position
            local look = movePart.CFrame.LookVector

            pcall(function()
                movePart.CFrame = CFrame.new(
                    pos + Vector3.new(0, 4, 0),
                    pos + look
                )
                zeroVel(vehicle)
            end)
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Auto anchoren",
    Callback = function()
        local vehicle = getVehicle()

        if vehicle then
            for _, part in ipairs(vehicle:GetDescendants()) do
                if part:IsA("BasePart") then
                    pcall(function()
                        part.Anchored = true
                    end)
                end
            end
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Auto unanchoren",
    Callback = function()
        local vehicle = getVehicle()

        if vehicle then
            for _, part in ipairs(vehicle:GetDescendants()) do
                if part:IsA("BasePart") then
                    pcall(function()
                        part.Anchored = false
                    end)
                end
            end
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Auto hochschleudern",
    Callback = function()
        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)

        if movePart then
            pcall(function()
                movePart.AssemblyLinearVelocity = Vector3.new(0, vehicleBoostPower * 2, 0)
            end)
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Frontflip",
    Callback = function()
        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)

        if movePart then
            pcall(function()
                movePart.AssemblyAngularVelocity = movePart.CFrame.RightVector * 60
                movePart.AssemblyLinearVelocity = movePart.CFrame.LookVector * 100 + Vector3.new(0, 50, 0)
            end)
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Backflip",
    Callback = function()
        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)

        if movePart then
            pcall(function()
                movePart.AssemblyAngularVelocity = movePart.CFrame.RightVector * -60
                movePart.AssemblyLinearVelocity = movePart.CFrame.LookVector * 100 + Vector3.new(0, 50, 0)
            end)
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Auto: Zufällige Farbe",
    Callback = function()
        local vehicle = getVehicle()

        if vehicle then
            local color = Color3.fromRGB(
                math.random(0, 255),
                math.random(0, 255),
                math.random(0, 255)
            )

            for _, part in ipairs(vehicle:GetDescendants()) do
                if part:IsA("BasePart") then
                    pcall(function()
                        part.Color = color
                    end)
                end
            end
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "TP zum nächsten Auto",
    Callback = function()
        local root = getRoot()
        local nearest = nil
        local nearestDist = math.huge

        for _, vehicle in ipairs(getAllVehicles()) do
            local movePart = getMovePart(vehicle)

            if movePart and root then
                local dist = (movePart.Position - root.Position).Magnitude

                if dist < nearestDist then
                    nearestDist = dist
                    nearest = movePart
                end
            end
        end

        if nearest and root then
            root.CFrame = nearest.CFrame * CFrame.new(0, 5, 0)
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Auto zu Spieler holen (sofort)",
    Callback = function()
        local vehicle = getAimedVehicleDirect()
        local root = getRoot()

        if vehicle and root then
            local movePart = getMovePart(vehicle)

            if movePart then
                movePart.CFrame = root.CFrame * CFrame.new(0, 0, -8)
                zeroVel(vehicle)
            end
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Auto zu Spieler holen (Tween)",
    Callback = function()
        local vehicle = getAimedVehicleDirect()
        local root = getRoot()

        if vehicle and root then
            tweenObject(
                vehicle,
                root.CFrame * CFrame.new(0, 0, -8)
            )
        end
    end
})

FahrzeugTab:CreateButton({
    Name = "Fahrzeuge zählen",
    Callback = function()
        notify("Fahrzeuge", #getAllVehicles() .. " Fahrzeuge gefunden")
    end
})

RammenTab:CreateParagraph({
    Title = "Rammen (Universell)",
    Content = "Ins eigene Auto setzen, Ziel wählen, starten. Noclip-Gleiten zum Ziel, Drehen, zurück. Velocity = klassisch, PivotTo = hartes Gleiten, Auto = erkennt selbst."
})

RammenTab:CreateDropdown({
    Name = "Antriebs-Modus",
    Options = {"Auto", "Velocity", "PivotTo"},
    CurrentOption = {"Auto"},
    MultipleOptions = false,

    Callback = function(option)
        if type(option) == "table" then
            ramMode = option[1] or "Auto"
        else
            ramMode = option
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
    Name = "Drehdauer am Ziel",
    Range = {0.5, 10},
    Increment = 0.5,
    CurrentValue = 2,

    Callback = function(value)
        ramSpinTime = value
    end
})

RammenTab:CreateSlider({
    Name = "Dreh-Speed",
    Range = {50, 2000},
    Increment = 50,
    CurrentValue = 400,

    Callback = function(value)
        ramSpinSpeed = value
    end
})

RammenTab:CreateSlider({
    Name = "Ankomm-Radius",
    Range = {5, 50},
    Increment = 1,
    CurrentValue = 15,

    Callback = function(value)
        ramArriveRange = value
    end
})

RammenTab:CreateSlider({
    Name = "Timeout",
    Range = {5, 60},
    Increment = 1,
    CurrentValue = 15,

    Callback = function(value)
        ramTimeout = value
    end
})

RammenTab:CreateToggle({
    Name = "Am Ende wieder einsteigen",
    CurrentValue = false,

    Callback = function(value)
        ramReenterOn = value
    end
})

RammenTab:CreateButton({
    Name = "RAMMEN: Ausgewählter Spieler (B)",
    Callback = ramTargetPlayer
})

RammenTab:CreateButton({
    Name = "RAMMEN: Fahrzeug im Fadenkreuz",
    Callback = ramTargetAimed
})

RammenTab:CreateButton({
    Name = "Rammen abbrechen",
    Callback = ramCancel
})

RammenTab:CreateButton({
    Name = "Ownership prüfen",
    Callback = function()
        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)

        if movePart then
            notify("Ownership", "Aktuell: " .. ramGetOwnership(movePart))
        else
            notify("Ownership", "Du sitzt in keinem Auto")
        end
    end
})

ZerstoerTab:CreateParagraph({
    Title = "Nur echte Funktionen",
    Content = "Alle nur-lokalen Effekte wurden entfernt. Diese Buttons funktionieren an deinem eigenen Auto, solange du drin sitzt — dann sieht es jeder."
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

        notify(
            "Objekte schieben",
            value and "LMB = weg | RMB = her" or "Aus"
        )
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
                tweenObject(
                    object,
                    targetRoot.CFrame * CFrame.new(0, 5, 12)
                )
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
                    movePart.AssemblyLinearVelocity =
                        Vector3.new(0, pushPower, 0)
                    movePart.AssemblyAngularVelocity =
                        Vector3.new(math.random(-50, 50), math.random(-50, 50), math.random(-50, 50))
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

        notify(
            "Objekte schieben",
            pushObjects and "An | LMB = weg | RMB = her" or "Aus",
            3
        )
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
        notify("Anti Überfahren",
            antiRunOverOn and "An | Autos bremsen in deiner Nähe" or "Aus")
    end

    if input.KeyCode == Enum.KeyCode.L then
        loadFly2()
    end

    if input.KeyCode == Enum.KeyCode.B then
        ramTargetPlayer()
    end

    if input.KeyCode == Enum.KeyCode.F then
        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)
        local camera = getCamera()

        if movePart and camera then
            pcall(function()
                movePart.AssemblyLinearVelocity =
                    camera.CFrame.LookVector * vehicleBoostPower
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

    if input.KeyCode == Enum.KeyCode.P
        and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then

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
    elseif antiRunOverOn then
        aimLab.Text = "Anti Überfahren aktiv | Radius " .. antiRunOverRange
    elseif vehicleFlyOn then
        aimLab.Text = "Vehicle Fly | WASD + Space/Strg | F Boost | G Bremse"
    elseif walkFlyOn then
        aimLab.Text = "WalkFly | WASD + Space/Strg"
    else
        aimLab.Text = freecamOn and "Freecam" or ""
    end
end)

RunService.Stepped:Connect(function()
    if vehicleNoclipOn and not ramRunning then
        local vehicle = getVehicle()

        if vehicle then
            for _, part in ipairs(vehicle:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end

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
    "Geladen | B = Rammen | H = Auto zu dir | C = Objekte schieben | V = WalkFly | M = Masse | N = Anti Überfahren | X = Panik-Stop | L = Fly2 | K = Zerstören | F = Boost | G = Bremse | Shift+P Freecam",
    5
)