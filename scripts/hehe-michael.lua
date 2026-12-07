local ok, err = pcall(function()

    local timeout = 0
    while not game:IsLoaded() and timeout < 10 do
        task.wait(0.5)
        timeout += 1
    end

    local Players           = game:GetService("Players")
    local UserInputService  = game:GetService("UserInputService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local VirtualUser       = game:GetService("VirtualUser")
    local LocalPlayer       = Players.LocalPlayer

    timeout = 0
    while not LocalPlayer and timeout < 10 do
        task.wait(0.5)
        LocalPlayer = Players.LocalPlayer
        timeout += 1
    end

    pcall(function()
        local np = game:GetService("CoreGui").RobloxGui:FindFirstChild("CoreScripts/NetworkPause")
        if np then
            if np:IsA("ScreenGui") then np.Enabled = false end
            np:Destroy()
        end
    end)

    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

    local Window = Rayfield:CreateWindow({
        name = "Simple Helper",
        subtitle = "by Helper",
        theme = "amethyst",
        sidebarLayout = true,
        configuration = {
            autoSave = true,
            autoLoad = true,
            fileName = "SimpleHelper",
        },
    })

    local MainTab  = Window:CreateTab({ name = "Main" })
    local FarmTab  = Window:CreateTab({ name = "Auto Farm" })
    local EggTab   = Window:CreateTab({ name = "Eggs" })
    local GhostTab = Window:CreateTab({ name = "Ghost" })
    local MoveTab  = Window:CreateTab({ name = "Movement" })
    local SetTab   = Window:CreateTab({ name = "Settings" })
    local MiscTab  = Window:CreateTab({ name = "Misc" })

    local notify = function(t, c)
        pcall(function()
            if Window.Notify then
                Window:Notify({ title = t, content = c, duration = 3 })
            elseif Window.Toast then
                Window:Toast({ title = t, subtitle = c, duration = 3 })
            end
        end)
    end

    local Config = {
        autoWinFire    = false,
        autoWinTP      = false,
        autoPadsToMe   = false,
        autoCollect    = false,
        autoRebirth    = false,
        autoCheckpoint = false,
        autoEgg        = false,
        eggID          = 3,
        eggAmount      = 1,
        eggDelay       = 0.5,
        ghostMode      = false,
        ghostOnWin     = true,
        ghostTrans     = 0.7,
        noclip         = false,
        flyEnabled     = false,
        flySpeed       = 50,
        tpDelay        = 0.4,
        padDelay       = 0.5,
        respawnWait    = true,
        collectRange   = 500,
        rebirthDelay   = 2,
    }

    local function getChar()
        local c = LocalPlayer.Character
        local root = c and c:FindFirstChild("HumanoidRootPart")
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health > 0 then
            return c, root, hum
        end
        return nil, nil, nil
    end

    local function killAndRespawn(char, hum)
        if Config.ghostOnWin and not Config.ghostMode then
            pcall(function()
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.Transparency = 0.7 end
                end
            end)
        end
        if hum and hum.Parent then hum.Health = 0 end
        local t0 = os.clock()
        while LocalPlayer.Character == char and os.clock() - t0 < 6 do
            task.wait(0.1)
        end
    end

    local function respawnWait()
        if not Config.respawnWait then return end
        local t0 = os.clock()
        while not getChar() and os.clock() - t0 < 10 do
            task.wait(0.1)
        end
        task.wait(0.4)
    end

    local ghostParts = {}

    local function applyGhost(char, on)
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                if on then
                    if ghostParts[part] == nil then
                        ghostParts[part] = { Transparency = part.Transparency, CanCollide = part.CanCollide }
                    end
                    part.Transparency = math.max(part.Transparency, Config.ghostTrans)
                    if part.Name ~= "HumanoidRootPart" then part.CanCollide = false end
                else
                    local saved = ghostParts[part]
                    if saved then
                        part.Transparency = saved.Transparency
                        part.CanCollide = saved.CanCollide
                        ghostParts[part] = nil
                    end
                end
            elseif part:IsA("Decal") then
                if on then
                    if ghostParts[part] == nil then
                        ghostParts[part] = { Transparency = part.Transparency }
                    end
                    part.Transparency = Config.ghostTrans
                else
                    local saved = ghostParts[part]
                    if saved then
                        part.Transparency = saved.Transparency
                        ghostParts[part] = nil
                    end
                end
            end
        end
    end

    MainTab:CreateSection({
        name = "Auto Win",
    })

    MainTab:CreateToggle({
        name = "Auto Win Fire",
        flag = "AutoWinFire",
        value = false,
        callback = function(v) Config.autoWinFire = v end,
    })

    MainTab:CreateToggle({
        name = "World4 Pads Reihe",
        flag = "AutoWinTP",
        value = false,
        callback = function(v) Config.autoWinTP = v end,
    })

    MainTab:CreateToggle({
        name = "Zu 3 Pads Reverse",
        flag = "AutoPadsToMe",
        value = false,
        callback = function(v) Config.autoPadsToMe = v end,
    })

    FarmTab:CreateSection({
        name = "Auto Farm",
    })

    FarmTab:CreateToggle({
        name = "Auto Collect",
        flag = "AutoCollect",
        value = false,
        callback = function(v) Config.autoCollect = v end,
    })

    FarmTab:CreateSlider({
        name = "Collect Reichweite",
        range = { 100, 2000 },
        increment = 10,
        value = 500,
        suffix = " studs",
        flag = "CollectRange",
        callback = function(v) Config.collectRange = v end,
    })

    FarmTab:CreateToggle({
        name = "Auto Rebirth",
        flag = "AutoRebirth",
        value = false,
        callback = function(v) Config.autoRebirth = v end,
    })

    FarmTab:CreateToggle({
        name = "Auto Checkpoints",
        flag = "AutoCheckpoint",
        value = false,
        callback = function(v) Config.autoCheckpoint = v end,
    })

    FarmTab:CreateSection({
        name = "Teleport",
    })

    FarmTab:CreateDropdown({
        name = "Zu World TP",
        options = { "World1", "World2", "World3", "World4" },
        flag = "WorldTP",
        callback = function(selected)
            local world = workspace:FindFirstChild(selected)
            if not world then return end
            local _, root = getChar()
            local first
            for _, o in ipairs(world:GetDescendants()) do
                if o:IsA("BasePart") then first = o break end
            end
            if first and root then
                root.CFrame = first.CFrame + Vector3.new(0, 5, 0)
                notify("Teleport", tostring(selected))
            end
        end,
    })

    EggTab:CreateSection({
        name = "Auto Egg",
    })

    EggTab:CreateToggle({
        name = "Auto Egg Oeffnen",
        flag = "AutoEgg",
        value = false,
        callback = function(v) Config.autoEgg = v end,
    })

    EggTab:CreateSlider({
        name = "Egg ID",
        range = { 1, 50 },
        increment = 1,
        value = 3,
        flag = "EggID",
        callback = function(v) Config.eggID = v end,
    })

    EggTab:CreateSlider({
        name = "Anzahl pro Oeffnen",
        range = { 1, 10 },
        increment = 1,
        value = 1,
        suffix = "x",
        flag = "EggAmount",
        callback = function(v) Config.eggAmount = v end,
    })

    EggTab:CreateSlider({
        name = "Egg Delay",
        range = { 0.1, 3 },
        increment = 0.1,
        value = 0.5,
        suffix = "s",
        flag = "EggDelay",
        callback = function(v) Config.eggDelay = v end,
    })

    EggTab:CreateButton({
        name = "Egg 1x manuell oeffnen",
        callback = function()
            pcall(function()
                ReplicatedStorage.EggRemotes.Open:FireServer(Config.eggID, Config.eggAmount)
            end)
            notify("Egg", "geoeffnet (ID " .. Config.eggID .. ")")
        end,
    })

    GhostTab:CreateSection({
        name = "Ghost Mode",
    })

    GhostTab:CreateToggle({
        name = "Ghost Mode",
        flag = "GhostMode",
        value = false,
        callback = function(v) Config.ghostMode = v end,
    })

    GhostTab:CreateToggle({
        name = "Ghost bei Auto Win",
        flag = "GhostOnWin",
        value = true,
        callback = function(v) Config.ghostOnWin = v end,
    })

    GhostTab:CreateSlider({
        name = "Transparenz",
        range = { 0.1, 1 },
        increment = 0.05,
        value = 0.7,
        flag = "GhostTrans",
        callback = function(v) Config.ghostTrans = v end,
    })

    MoveTab:CreateSection({
        name = "Movement",
    })

    MoveTab:CreateToggle({
        name = "Noclip",
        flag = "Noclip",
        value = false,
        callback = function(v) Config.noclip = v end,
    })

    MoveTab:CreateSlider({
        name = "Fly Speed",
        range = { 10, 200 },
        increment = 5,
        value = 50,
        flag = "FlySpeed",
        callback = function(v) Config.flySpeed = v end,
    })

    MoveTab:CreateButton({
        name = "Fly An/Aus (F)",
        callback = function()
            Config.flyEnabled = not Config.flyEnabled
            notify("Fly", Config.flyEnabled and "AN" or "AUS")
        end,
    })

    MoveTab:CreateButton({
        name = "Refresh Charakter",
        callback = function()
            local c = LocalPlayer.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if h then h.Health = 0 end
        end,
    })

    SetTab:CreateSection({
        name = "Timings",
    })

    SetTab:CreateSlider({
        name = "Pad Teleport Delay",
        range = { 0.1, 2 },
        increment = 0.1,
        value = 0.4,
        suffix = "s",
        flag = "TPDelay",
        callback = function(v) Config.tpDelay = v end,
    })

    SetTab:CreateSlider({
        name = "3 Pads Delay",
        range = { 0.1, 3 },
        increment = 0.1,
        value = 0.5,
        suffix = "s",
        flag = "PadDelay",
        callback = function(v) Config.padDelay = v end,
    })

    SetTab:CreateSlider({
        name = "Rebirth Delay",
        range = { 1, 10 },
        increment = 0.5,
        value = 2,
        suffix = "s",
        flag = "RebirthDelay",
        callback = function(v) Config.rebirthDelay = v end,
    })

    SetTab:CreateToggle({
        name = "Auf Respawn warten",
        flag = "RespawnWait",
        value = true,
        callback = function(v) Config.respawnWait = v end,
    })

    MiscTab:CreateSection({
        name = "Sonstiges",
    })

    MiscTab:CreateButton({
        name = "Positionen kopieren",
        callback = function()
            local rows = {}
            for _, o in ipairs(workspace:GetDescendants()) do
                if o.Name == "SectionAwardPart" and o:IsA("BasePart") then
                    table.insert(rows, string.format("%.1f, %.1f, %.1f", o.Position.X, o.Position.Y, o.Position.Z))
                end
            end
            local text = table.concat(rows, "\n")
            print(text)
            if setclipboard then setclipboard(text) end
            notify("Positionen", #rows .. " kopiert")
        end,
    })

    MiscTab:CreateButton({
        name = "Pets Slot 0 loeschen",
        callback = function()
            local pets = LocalPlayer:FindFirstChild("Pets")
            if not pets then return end
            local n = 0
            for _, pet in ipairs(pets:GetChildren()) do
                if pet:GetAttribute("Slot") == 0 then
                    pet:Destroy()
                    n += 1
                end
            end
            notify("Pets", n .. " geloescht")
        end,
    })

    MiscTab:CreateButton({
        name = "Server Rejoin",
        callback = function()
            pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer) end)
        end,
    })

    MiscTab:CreateButton({
        name = "JobId kopieren",
        callback = function()
            if setclipboard then setclipboard(game.JobId) notify("JobId", "kopiert") end
        end,
    })

    LocalPlayer.CharacterAdded:Connect(function(char)
        task.wait(0.3)
        if Config.ghostMode then
            pcall(function() applyGhost(char, true) end)
        end
    end)

    task.spawn(function()
        while true do
            task.wait(0.2)
            pcall(function()
                local char = LocalPlayer.Character
                if char then applyGhost(char, Config.ghostMode) end
            end)
        end
    end)

    task.spawn(function()
        while true do
            task.wait(0.1)
            if Config.noclip then
                pcall(function()
                    local char = LocalPlayer.Character
                    if not char then return end
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                            part.CanCollide = false
                        end
                    end
                end)
            end
        end
    end)

    local bodyVel, bodyGyro

    task.spawn(function()
        while true do
            task.wait(0.05)
            if Config.flyEnabled then
                pcall(function()
                    local char, root = getChar()
                    if not root then return end

                    if not bodyVel or not bodyVel.Parent then
                        bodyVel = Instance.new("BodyVelocity")
                        bodyVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                        bodyVel.Parent = root
                    end
                    if not bodyGyro or not bodyGyro.Parent then
                        bodyGyro = Instance.new("BodyGyro")
                        bodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
                        bodyGyro.P = 9e4
                        bodyGyro.Parent = root
                    end

                    local cam = workspace.CurrentCamera
                    local dir = Vector3.zero
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

                    if dir.Magnitude > 0 then dir = dir.Unit end
                    bodyVel.Velocity = dir * Config.flySpeed
                    bodyGyro.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)
                end)
            else
                if bodyVel then bodyVel:Destroy() bodyVel = nil end
                if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
            end
        end
    end)

    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.F then
            Config.flyEnabled = not Config.flyEnabled
            notify("Fly", Config.flyEnabled and "AN" or "AUS")
        end
    end)

    task.spawn(function()
        while true do
            task.wait(0.3)
            if Config.autoCollect then
                pcall(function()
                    local char, root = getChar()
                    if not root then return end

                    local targets = {}
                    for _, o in ipairs(workspace:GetDescendants()) do
                        if o:IsA("BasePart") then
                            local n = o.Name:lower()
                            if n:find("coin") or n:find("collect") or n:find("gem") or n:find("orb") then
                                local d = (o.Position - root.Position).Magnitude
                                if d <= Config.collectRange then
                                    table.insert(targets, { part = o, dist = d })
                                end
                            end
                        end
                    end
                    table.sort(targets, function(a, b) return a.dist < b.dist end)

                    if #targets > 0 then
                        local t = targets[1].part
                        if t and t.Parent then
                            if firetouchinterest then
                                firetouchinterest(root, t, 0)
                                task.wait(0.05)
                                firetouchinterest(root, t, 1)
                            else
                                root.CFrame = t.CFrame + Vector3.new(0, 3, 0)
                            end
                        end
                    end
                end)
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(Config.rebirthDelay)
            if Config.autoRebirth then
                pcall(function()
                    for _, o in ipairs(game:GetDescendants()) do
                        if o:IsA("RemoteEvent") then
                            local n = o.Name:lower()
                            if n:find("rebirth") or n:find("prestige") then
                                o:FireServer()
                                break
                            end
                        end
                    end
                end)
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(1)
            if Config.autoCheckpoint then
                pcall(function()
                    local char, root = getChar()
                    if not root then return end

                    local nearest, nd
                    for _, o in ipairs(workspace:GetDescendants()) do
                        if o:IsA("BasePart") then
                            local n = o.Name:lower()
                            if n:find("checkpoint") or n:find("stage") then
                                local d = (o.Position - root.Position).Magnitude
                                if d < 200 and (not nd or d < nd) then
                                    nearest, nd = o, d
                                end
                            end
                        end
                    end
                    if nearest then
                        root.CFrame = nearest.CFrame + Vector3.new(0, 3, 0)
                    end
                end)
            end
        end
    end)

    task.spawn(function()
        while true do
            if Config.autoEgg then
                pcall(function()
                    local remotes = ReplicatedStorage:FindFirstChild("EggRemotes")
                    if remotes then
                        local open = remotes:FindFirstChild("Open")
                        if open then
                            open:FireServer(Config.eggID, Config.eggAmount)
                        end
                    end
                end)
            end
            task.wait(Config.eggDelay)
        end
    end)

    task.spawn(function()
        while true do
            task.wait(0.2)

            if Config.autoWinTP then
                pcall(function()
                    local char, root, hum = getChar()
                    if not char then return end

                    local world = workspace:FindFirstChild("World4")
                    if not world then return end

                    local pads = {}
                    for _, o in ipairs(world:GetDescendants()) do
                        if o.Name == "SectionAwardPart" and o:IsA("BasePart") then
                            table.insert(pads, o)
                        end
                    end
                    table.sort(pads, function(a, b) return a.Position.Magnitude < b.Position.Magnitude end)

                    for _, pad in ipairs(pads) do
                        if not Config.autoWinTP then return end
                        if root.Parent then
                            root.CFrame = pad.CFrame + Vector3.new(0, 3, 0)
                            task.wait(Config.tpDelay)
                        else return end
                    end

                    if not Config.autoWinTP then return end
                    killAndRespawn(char, hum)
                    respawnWait()
                end)

            elseif Config.autoPadsToMe then
                pcall(function()
                    local char, root, hum = getChar()
                    if not char then return end

                    local padCFrames = {
                        CFrame.new(-604.657471, 680.416504, 1935.35535, 1, 0, 0, 0, 1, 0, 0, 0, 1),
                        CFrame.new(-604.657471, 680.416504, 2317.35547, 1, 0, 0, 0, 1, 0, 0, 0, 1),
                        CFrame.new(-604.657471, 680.416504, 3227.35547, 1, 0, 0, 0, 1, 0, 0, 0, 1),
                    }

                    for i = 1, #padCFrames do
                        if not Config.autoPadsToMe then return end
                        if not root.Parent then return end

                        root.CFrame = padCFrames[i] + Vector3.new(0, 3, 0)
                        task.wait(Config.padDelay)

                        pcall(function()
                            if LocalPlayer.RequestStreamAroundAsync then
                                LocalPlayer:RequestStreamAroundAsync(padCFrames[i].Position)
                            end
                        end)
                    end

                    if not Config.autoPadsToMe then return end
                    killAndRespawn(char, hum)
                    respawnWait()
                end)

            elseif Config.autoWinFire then
                pcall(function()
                    local char, root, hum = getChar()
                    if not char then return end

                    local targetPos = Vector3.new(-604.657471, 680.416504, 3227.35547)

                    if (root.Position - targetPos).Magnitude > 30 then
                        root.CFrame = CFrame.new(targetPos + Vector3.new(0, 5, 0))
                        task.wait(0.3)
                    end

                    if not firetouchinterest then return end

                    local best, bestD
                    for _, o in ipairs(workspace:GetDescendants()) do
                        if o.Name == "SectionAwardPart" and o:IsA("BasePart") then
                            local d = (o.Position - targetPos).Magnitude
                            if d < 12 and (not bestD or d < bestD) then
                                best, bestD = o, d
                            end
                        end
                    end

                    if best then
                        firetouchinterest(root, best, 0)
                        task.wait(0.05)
                        firetouchinterest(root, best, 1)
                        task.wait(0.2)
                        if hum and hum.Health > 0 then
                            killAndRespawn(char, hum)
                        end
                        respawnWait()
                    end
                end)
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(90)
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end)

    notify("Simple Helper", "geladen - Taste F = Fly")
end)

if not ok then
    warn("Simple Helper Fehler: " .. tostring(err) .. "\n" .. debug.traceback())
end