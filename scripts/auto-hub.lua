local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Window = Rayfield:CreateWindow({
    Name = "Auto Hub",
    LoadingTitle = "Auto Hub",
    LoadingSubtitle = "Cars -> OwnedCars Sync",
    ConfigurationSaving = { Enabled = true, FolderName = "AutoHub", FileName = "Settings" },
    KeySystem = false
})

local Connections = {}

local function track(c)
    table.insert(Connections, c)
    return c
end

local function GetOwnedFolder()
    local f = LocalPlayer:FindFirstChild("OwnedCars")
    if not f then
        f = Instance.new("Folder")
        f.Name = "OwnedCars"
        f.Parent = LocalPlayer
    end
    return f
end

local function FindCarsFolder()
    local src = LocalPlayer:FindFirstChild("Cars", true)
        or ReplicatedStorage:FindFirstChild("Cars", true)
        or workspace:FindFirstChild("Cars", true)
    return src
end

local function SyncCars()
    local src = FindCarsFolder()
    local dst = GetOwnedFolder()
    local added = 0
    if src then
        for _, car in ipairs(src:GetChildren()) do
            if not dst:FindFirstChild(car.Name) then
                local ok = pcall(function()
                    local clone = car:Clone()
                    clone.Name = car.Name
                    clone.Parent = dst
                end)
                if ok then added = added + 1 end
            end
        end
    end
    return added, src
end

local function GetCars()
    SyncCars()
    local list = {}
    local folder = LocalPlayer:FindFirstChild("OwnedCars") or LocalPlayer:FindFirstChild("Cars")
    if folder then
        for _, v in ipairs(folder:GetChildren()) do
            table.insert(list, v.Name)
        end
    end
    if #list == 0 then
        table.insert(list, "Keine Cars gefunden")
    end
    return list
end

local function SpawnCar(name)
    local Event = ReplicatedStorage:FindFirstChild("SpawnCar")
    if Event then Event:FireServer(name) end
end

local function DeleteCar()
    local Event = ReplicatedStorage:FindFirstChild("DeleteCar")
    if not Event then return end
    local ownFolder = LocalPlayer:FindFirstChild("OwnedCars")
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local removed = 0
    for _, model in ipairs(workspace:GetChildren()) do
        if model:IsA("Model") and model ~= char then
            local mine = false
            if ownFolder and ownFolder:FindFirstChild(model.Name) then mine = true end
            local owner = model:FindFirstChild("Owner") or model:FindFirstChildWhichIsA("ObjectValue")
            if owner and owner.Value == LocalPlayer then mine = true end
            if model:GetAttribute("Owner") == LocalPlayer.Name then mine = true end
            if not mine and root and model.PrimaryPart then
                if model.Name:lower():find("car") and (model.PrimaryPart.Position - root.Position).Magnitude < 35 then
                    mine = true
                end
            end
            if mine then
                Event:FireServer(model)
                removed = removed + 1
            end
        end
    end
    Rayfield:Notify({ Title = "Auto Hub", Content = removed .. " Auto(s) geloescht", Duration = 3 })
end

local function GetVehicle()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then
        return hum.SeatPart.Parent
    end
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChildWhichIsA("VehicleSeat", true) then
            if v.PrimaryPart and char.PrimaryPart and (v.PrimaryPart.Position - char.PrimaryPart.Position).Magnitude < 30 then
                return v
            end
        end
    end
    return nil
end

local function GetSeat(veh)
    if not veh then return nil end
    return veh:FindFirstChildWhichIsA("VehicleSeat", true)
end

local function GetRoot(veh)
    if not veh then return nil end
    return veh.PrimaryPart or veh:FindFirstChildWhichIsA("BasePart")
end

local State = {
    SpeedEnabled = false,
    SpeedMult = 2,
    Noclip = false,
    PlayerNoclip = false,
    Fly = false,
    FlySpeed = 60,
    Lift = false,
    LiftHeight = 4,
    AutoSpawn = false,
    AntiFlip = false,
    Hover = false,
    NeonRave = false,
    SelectedCar = "",
    SpawnDelay = 3
}

local function applySpeed()
    task.spawn(function()
        while State.SpeedEnabled do
            local seat = GetSeat(GetVehicle())
            if seat then
                seat.MaxSpeed = 32 * State.SpeedMult
                seat.Torque = math.max(seat.Torque, 8) * State.SpeedMult
            end
            task.wait(0.5)
        end
        local seat = GetSeat(GetVehicle())
        if seat then pcall(function() seat.MaxSpeed = 32 seat.Torque = 8 end) end
    end)
end

local function applyLift()
    task.spawn(function()
        while State.Lift do
            local veh = GetVehicle()
            if veh then
                for _, c in ipairs(veh:GetDescendants()) do
                    if c:IsA("SpringConstraint") then
                        c.FreeLength = c.FreeLength + State.LiftHeight
                    elseif c:IsA("PrismaticConstraint") or c:IsA("HingeConstraint") then
                        c.TargetPosition = (c.TargetPosition or 0) + State.LiftHeight
                    end
                end
            end
            task.wait(1)
        end
    end)
end

track(RunService.Stepped:Connect(function()
    if State.Noclip then
        local char = LocalPlayer.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end
    end
    if State.PlayerNoclip then
        local char = LocalPlayer.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end
    end
    if State.AntiFlip then
        local root = GetRoot(GetVehicle())
        if root then
            local _, y, z = root.CFrame:ToOrientation()
            if math.abs(math.deg(z)) > 30 then
                root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, y, 0)
            end
        end
    end
end))

local flyConn, flyVel = nil, nil
local function toggleFly(on)
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if flyVel then flyVel:Destroy() flyVel = nil end
    if not on then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    flyVel = Instance.new("BodyVelocity")
    flyVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    flyVel.Velocity = Vector3.zero
    flyVel.Parent = root
    flyConn = track(RunService.RenderStepped:Connect(function()
        local cam = workspace.CurrentCamera
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
        flyVel.Velocity = move * State.FlySpeed
    end))
end

local function applyNeon()
    task.spawn(function()
        local hue = 0
        while State.NeonRave do
            local veh = GetVehicle()
            if veh then
                hue = (hue + 0.01) % 1
                for _, p in ipairs(veh:GetDescendants()) do
                    if p:IsA("PointLight") or p:IsA("SpotLight") then
                        p.Color = Color3.fromHSV(hue, 1, 1)
                    elseif p:IsA("BasePart") and p.Material == Enum.Material.Neon then
                        p.Color = Color3.fromHSV(hue, 1, 1)
                    end
                end
            end
            task.wait(0.05)
        end
    end)
end

task.spawn(function()
    while true do
        if State.AutoSpawn and State.SelectedCar ~= "" and State.SelectedCar ~= "Keine Cars gefunden" then
            if not GetVehicle() then SpawnCar(State.SelectedCar) end
        end
        task.wait(State.SpawnDelay)
    end
end)

local Main = Window:CreateTab("Cars", "car")
local Mods = Window:CreateTab("Auto Mods", "gauge")
local Move = Window:CreateTab("Movement", "wind")
local Visuals = Window:CreateTab("Visuals", "sparkles")
local Misc = Window:CreateTab("Misc", "settings")

Main:CreateSection("OwnedCars Sync")

Main:CreateButton({
    Name = "Alle Cars kopieren (Cars -> OwnedCars)",
    Callback = function()
        local added, src = SyncCars()
        if src then
            Rayfield:Notify({ Title = "Sync", Content = added .. " Cars nach OwnedCars kopiert", Duration = 4 })
        else
            Rayfield:Notify({ Title = "Sync", Content = "Cars Ordner nicht gefunden", Duration = 4 })
        end
        CarDropdown:Refresh(GetCars(), false)
    end
})

Main:CreateSection("Spawning")

CarDropdown = Main:CreateDropdown({
    Name = "Auto auswaehlen (OwnedCars)",
    Options = GetCars(),
    CurrentOption = {},
    MultipleOptions = false,
    Flag = "SelectedCar",
    Callback = function(opt)
        State.SelectedCar = opt and opt[1] or ""
    end
})

Main:CreateButton({
    Name = "Car Liste Refreshen",
    Callback = function()
        SyncCars()
        CarDropdown:Refresh(GetCars(), false)
        Rayfield:Notify({ Title = "Auto Hub", Content = "Liste aktualisiert", Duration = 3 })
    end
})

Main:CreateButton({
    Name = "Auto Spawnen",
    Callback = function()
        if State.SelectedCar ~= "" and State.SelectedCar ~= "Keine Cars gefunden" then
            SpawnCar(State.SelectedCar)
        else
            Rayfield:Notify({ Title = "Auto Hub", Content = "Erst ein Auto auswaehlen", Duration = 3 })
        end
    end
})

Main:CreateToggle({
    Name = "Auto-Spawn (wenn kein Auto da)",
    CurrentValue = false,
    Flag = "AutoSpawn",
    Callback = function(v) State.AutoSpawn = v end
})

Main:CreateSlider({
    Name = "Auto-Spawn Delay",
    Range = { 1, 15 },
    Increment = 1,
    Suffix = "s",
    CurrentValue = 3,
    Flag = "SpawnDelay",
    Callback = function(v) State.SpawnDelay = v end
})

Main:CreateSection("Loeschen")

Main:CreateButton({ Name = "Mein Auto Loeschen", Callback = DeleteCar })

Main:CreateButton({
    Name = "Auto Respawnen (Delete + Spawn)",
    Callback = function()
        DeleteCar()
        task.wait(1)
        if State.SelectedCar ~= "" then SpawnCar(State.SelectedCar) end
    end
})

Main:CreateButton({
    Name = "OwnedCars Leeren",
    Callback = function()
        local f = LocalPlayer:FindFirstChild("OwnedCars")
        if f then f:ClearAllChildren() end
        CarDropdown:Refresh(GetCars(), false)
    end
})

Main:CreateParagraph({ Title = "Auto Hub", Content = "Cars werden aus dem Cars Ordner in LocalPlayer.OwnedCars kopiert.\nDropdown liest danach OwnedCars." })

Mods:CreateSection("Speed")

Mods:CreateToggle({
    Name = "Speed Boost",
    CurrentValue = false,
    Flag = "SpeedEnabled",
    Callback = function(v) State.SpeedEnabled = v applySpeed() end
})

Mods:CreateSlider({
    Name = "Speed Multiplikator",
    Range = { 1, 10 },
    Increment = 0.5,
    Suffix = "x",
    CurrentValue = 2,
    Flag = "SpeedMult",
    Callback = function(v) State.SpeedMult = v end
})

Mods:CreateButton({
    Name = "Turbo (MaxSpeed x2)",
    Callback = function()
        local seat = GetSeat(GetVehicle())
        if seat then seat.MaxSpeed = seat.MaxSpeed * 2 Rayfield:Notify({ Title = "Auto Hub", Content = "Turbo an", Duration = 3 }) end
    end
})

Mods:CreateButton({
    Name = "Torque x3",
    Callback = function()
        local seat = GetSeat(GetVehicle())
        if seat then seat.Torque = seat.Torque * 3 end
    end
})

Mods:CreateSection("Stance")

Mods:CreateToggle({
    Name = "Lift-Kit (Reifenabstand erhoehen)",
    CurrentValue = false,
    Flag = "Lift",
    Callback = function(v) State.Lift = v applyLift() end
})

Mods:CreateSlider({
    Name = "Lift Hoehe",
    Range = { 1, 15 },
    Increment = 0.5,
    Suffix = " studs",
    CurrentValue = 4,
    Flag = "LiftHeight",
    Callback = function(v) State.LiftHeight = v end
})

Mods:CreateToggle({
    Name = "Hover Mode",
    CurrentValue = false,
    Flag = "Hover",
    Callback = function(v)
        State.Hover = v
        task.spawn(function()
            while State.Hover do
                local root = GetRoot(GetVehicle())
                if root then
                    root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 3, root.AssemblyLinearVelocity.Z)
                end
                task.wait(0.1)
            end
        end)
    end
})

Mods:CreateToggle({
    Name = "Anti-Flip",
    CurrentValue = false,
    Flag = "AntiFlip",
    Callback = function(v) State.AntiFlip = v end
})

Mods:CreateButton({
    Name = "Speed Reset",
    Callback = function()
        local seat = GetSeat(GetVehicle())
        if seat then seat.MaxSpeed = 32 seat.Torque = 8 end
    end
})

Mods:CreateButton({
    Name = "Alle Bremsen loesen",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            for _, c in ipairs(veh:GetDescendants()) do
                if (c:IsA("HingeConstraint") or c:IsA("PrismaticConstraint")) and c.ActuatorType == Enum.ActuatorType.Motor then
                    c.MotorMaxTorque = math.huge
                end
            end
        end
    end
})

Move:CreateSection("Movement")

Move:CreateToggle({
    Name = "Vehicle Noclip",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(v) State.Noclip = v end
})

Move:CreateToggle({
    Name = "Player Noclip",
    CurrentValue = false,
    Flag = "PlayerNoclip",
    Callback = function(v) State.PlayerNoclip = v end
})

Move:CreateToggle({
    Name = "Car Fly (WASD + Space/Ctrl)",
    CurrentValue = false,
    Flag = "Fly",
    Callback = function(v) State.Fly = v toggleFly(v) end
})

Move:CreateSlider({
    Name = "Fly Speed",
    Range = { 10, 300 },
    Increment = 5,
    Suffix = " studs",
    CurrentValue = 60,
    Flag = "FlySpeed",
    Callback = function(v) State.FlySpeed = v end
})

Move:CreateButton({
    Name = "Ins Auto Teleporten",
    Callback = function()
        local root = GetRoot(GetVehicle())
        local char = LocalPlayer.Character
        if root and char and char.PrimaryPart then
            char.PrimaryPart.CFrame = root.CFrame * CFrame.new(0, 5, 0)
        end
    end
})

Move:CreateButton({
    Name = "Auto Aufrichten",
    Callback = function()
        local root = GetRoot(GetVehicle())
        if root then
            local _, y = root.CFrame:ToOrientation()
            root.CFrame = CFrame.new(root.Position + Vector3.new(0, 5, 0)) * CFrame.Angles(0, y, 0)
        end
    end
})

Move:CreateButton({
    Name = "Forward Boost",
    Callback = function()
        local root = GetRoot(GetVehicle())
        if root then root.AssemblyLinearVelocity = root.CFrame.LookVector * 150 end
    end
})

Move:CreateButton({
    Name = "Auto Stoppen",
    Callback = function()
        local root = GetRoot(GetVehicle())
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end
})

Move:CreateButton({
    Name = "Auto Jump",
    Callback = function()
        local root = GetRoot(GetVehicle())
        if root then
            root.AssemblyLinearVelocity = root.AssemblyLinearVelocity + Vector3.new(0, 80, 0)
        end
    end
})

Move:CreateSlider({
    Name = "Gravity",
    Range = { 0, 300 },
    Increment = 5,
    CurrentValue = 196,
    Flag = "Gravity",
    Callback = function(v) workspace.Gravity = v end
})

Visuals:CreateSection("Lights")

Visuals:CreateButton({
    Name = "Headlights An",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            for _, p in ipairs(veh:GetDescendants()) do
                if p:IsA("SpotLight") or p:IsA("PointLight") then p.Enabled = true end
            end
        end
    end
})

Visuals:CreateButton({
    Name = "Headlights Aus",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            for _, p in ipairs(veh:GetDescendants()) do
                if p:IsA("SpotLight") or p:IsA("PointLight") then p.Enabled = false end
            end
        end
    end
})

Visuals:CreateToggle({
    Name = "Neon Rave",
    CurrentValue = false,
    Flag = "NeonRave",
    Callback = function(v) State.NeonRave = v applyNeon() end
})

Visuals:CreateButton({
    Name = "Auto Unsichtbar",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            for _, p in ipairs(veh:GetDescendants()) do
                if p:IsA("BasePart") and not p:IsA("VehicleSeat") then p.Transparency = 0.8 end
            end
        end
    end
})

Visuals:CreateButton({
    Name = "Auto Sichtbar",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            for _, p in ipairs(veh:GetDescendants()) do
                if p:IsA("BasePart") then p.Transparency = 0 end
            end
        end
    end
})

Visuals:CreateButton({
    Name = "ESP Highlight",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            local hl = Instance.new("Highlight")
            hl.FillColor = Color3.fromRGB(150, 92, 255)
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.Parent = veh
        end
    end
})

Visuals:CreateButton({
    Name = "Alle Teile Neon",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            for _, p in ipairs(veh:GetDescendants()) do
                if p:IsA("BasePart") then p.Material = Enum.Material.Neon end
            end
        end
    end
})

Visuals:CreateButton({
    Name = "Alle Teile SmoothPlastic",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            for _, p in ipairs(veh:GetDescendants()) do
                if p:IsA("BasePart") then p.Material = Enum.Material.SmoothPlastic end
            end
        end
    end
})

Visuals:CreateButton({
    Name = "Farbe Lila",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            for _, p in ipairs(veh:GetDescendants()) do
                if p:IsA("BasePart") and not p:IsA("VehicleSeat") then p.Color = Color3.fromRGB(150, 92, 255) end
            end
        end
    end
})

Visuals:CreateButton({
    Name = "Farbe Schwarz",
    Callback = function()
        local veh = GetVehicle()
        if veh then
            for _, p in ipairs(veh:GetDescendants()) do
                if p:IsA("BasePart") and not p:IsA("VehicleSeat") then p.Color = Color3.fromRGB(20, 20, 20) end
            end
        end
    end
})

Misc:CreateSection("Settings")

Misc:CreateButton({
    Name = "Settings Speichern",
    Callback = function()
        Rayfield:SaveConfiguration()
        Rayfield:Notify({ Title = "Auto Hub", Content = "Gespeichert", Duration = 3 })
    end
})

Misc:CreateButton({
    Name = "Settings Laden",
    Callback = function() Rayfield:LoadConfiguration() end
})

Misc:CreateButton({
    Name = "Settings Loeschen",
    Callback = function() Rayfield:DeleteConfiguration() end
})

Misc:CreateToggle({
    Name = "Notifications",
    CurrentValue = true,
    Flag = "Notify",
    Callback = function(v) Rayfield.NotificationsDisabled = not v end
})

Misc:CreateButton({
    Name = "UI Minimieren",
    Callback = function() Rayfield:ToggleUI() end
})

Misc:CreateButton({
    Name = "Toggle Key (RightShift)",
    Callback = function() Rayfield:Notify({ Title = "Key", Content = "RightShift = UI an/aus", Duration = 4 }) end
})

Misc:CreateButton({
    Name = "Hub Neustarten",
    Callback = function()
        for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
        Rayfield:Destroy()
        loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
    end
})

Misc:CreateButton({
    Name = "Cars Sync",
    Callback = function() SyncCars() Rayfield:Notify({ Title = "Sync", Content = "OwnedCars aktualisiert", Duration = 3 }) end
})

Misc:CreateButton({
    Name = "UI Schliessen",
    Callback = function() Rayfield:Destroy() end
})

Misc:CreateButton({
    Name = "UNLOAD HUB",
    Callback = function()
        for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
        State.SpeedEnabled = false
        State.Lift = false
        State.Noclip = false
        State.PlayerNoclip = false
        State.AntiFlip = false
        State.Hover = false
        State.NeonRave = false
        State.AutoSpawn = false
        toggleFly(false)
        Rayfield:Destroy()
    end
})

SyncCars()
CarDropdown:Refresh(GetCars(), false)

Rayfield:Notify({ Title = "Auto Hub", Content = "Geladen", Duration = 5 })