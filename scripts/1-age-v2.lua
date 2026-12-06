local ok, err = pcall(function()
    local timeout = 0
    while not game:IsLoaded() and timeout < 10 do
        task.wait(0.5)
        timeout += 1
    end

    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Players.LocalPlayer

    timeout = 0
    while not LocalPlayer and timeout < 10 do
        task.wait(0.5)
        LocalPlayer = Players.LocalPlayer
        timeout += 1
    end

    local httpResult = game:HttpGet("https://sirius.menu/rayfield")
    assert(httpResult and #httpResult > 100, "Rayfield nicht geladen")

    local Rayfield = loadstring(httpResult)()

    local Window = Rayfield:CreateWindow({
        Name = "+1 Age Hub",
        LoadingTitle = "+1 Age Hub",
        LoadingSubtitle = "by CoolStudios",
        Theme = "Amethyst",
        ConfigurationSaving = {Enabled = false},
        KeySystem = false
    })

    local SpinTab = Window:CreateTab("Spins")
    local FarmTab = Window:CreateTab("Auto Farm")
    local RemoteTab = Window:CreateTab("Remotes")
    local Extra = Window:CreateTab("Extra")

    local notify = function(t, c)
        pcall(function() Rayfield:Notify({Title = t, Content = c, Duration = 3}) end)
    end

    local spinValueLoop = false
    local spinDelay = 1.5
    local autoFarm = false
    local farmDelay = 0.3
    local farmOnlyNearby = false
    local farmRange = 50
    local autoSpin = false
    local targetRemote = nil
    local autoClick = false
    local clickDelay = 0.2

    local function getSpins()
        local s = LocalPlayer:FindFirstChild("Spins")
        if not s then
            local ls = LocalPlayer:FindFirstChild("leaderstats")
            if ls then s = ls:FindFirstChild("Spins") end
        end
        return s
    end

    local function getRoot()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    SpinTab:CreateParagraph({Title = "Spins", Content = "Spins Wert setzen und loopen."})

    SpinTab:CreateButton({
        Name = "Spins auf 999999999",
        Callback = function()
            local s = getSpins()
            if s then
                s.Value = 999999999
                notify("Spins", "gesetzt")
            else
                notify("Spins", "Spins nicht gefunden")
            end
        end
    })

    SpinTab:CreateToggle({
        Name = "inf Spins (Loop)",
        CurrentValue = false,
        Flag = "SpinValueLoop",
        Callback = function(v)
            spinValueLoop = v
            if v then
                task.spawn(function()
                    while spinValueLoop do
                        pcall(function()
                            local s = getSpins()
                            if s and s.Value < 999999999 then
                                s.Value = 999999999
                            end
                        end)
                        task.wait(2)
                    end
                end)
            end
        end
    })

    SpinTab:CreateToggle({
        Name = "Auto Spin",
        CurrentValue = false,
        Flag = "AutoSpin",
        Callback = function(v) autoSpin = v end
    })

    SpinTab:CreateSlider({
        Name = "Spin Delay",
        Range = {0.5, 5},
        Increment = 0.1,
        CurrentValue = 1.5,
        Callback = function(v) spinDelay = v end
    })

    FarmTab:CreateParagraph({Title = "Auto Farm Age", Content = "Feuert automatisch alle ClickDetectors im Workspace."})

    FarmTab:CreateToggle({
        Name = "Auto Farm Age",
        CurrentValue = false,
        Flag = "AutoFarmAge",
        Callback = function(v) autoFarm = v end
    })

    FarmTab:CreateSlider({
        Name = "Farm Delay",
        Range = {0.1, 3},
        Increment = 0.1,
        CurrentValue = 0.3,
        Callback = function(v) farmDelay = v end
    })

    FarmTab:CreateToggle({
        Name = "Nur in Reichweite",
        CurrentValue = false,
        Flag = "FarmNear",
        Callback = function(v) farmOnlyNearby = v end
    })

    FarmTab:CreateSlider({
        Name = "Reichweite",
        Range = {10, 500},
        Increment = 10,
        CurrentValue = 50,
        Callback = function(v) farmRange = v end
    })

    FarmTab:CreateParagraph({Title = "MouseClicked", Content = "Feuert ReplicatedStorage.MouseClicked."})

    FarmTab:CreateToggle({
        Name = "Auto MouseClicked",
        CurrentValue = false,
        Flag = "AutoClick",
        Callback = function(v) autoClick = v end
    })

    FarmTab:CreateSlider({
        Name = "Click Delay",
        Range = {0.05, 2},
        Increment = 0.05,
        CurrentValue = 0.2,
        Callback = function(v) clickDelay = v end
    })

    local function getClickDetectors()
        local list = {}
        local root = getRoot()
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("ClickDetector") then
                if farmOnlyNearby and root and v.Parent and v.Parent:IsA("BasePart") then
                    if (root.Position - v.Parent.Position).Magnitude <= farmRange then
                        table.insert(list, v)
                    end
                else
                    table.insert(list, v)
                end
            end
        end
        return list
    end

    task.spawn(function()
        while true do
            task.wait(farmDelay)
            if autoFarm then
                pcall(function()
                    for _, click in ipairs(getClickDetectors()) do
                        if not autoFarm then break end
                        fireclickdetector(click)
                        task.wait(farmDelay)
                    end
                end)
            end
        end
    end)

    task.spawn(function()
        local mouseClicked = ReplicatedStorage:FindFirstChild("MouseClicked")
        while true do
            task.wait(clickDelay)
            if autoClick and mouseClicked and mouseClicked:IsA("RemoteEvent") then
                pcall(function() mouseClicked:FireServer() end)
            end
        end
    end)

    local allRemotes = {}
    for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            table.insert(allRemotes, v)
        end
    end

    for _, remote in ipairs(allRemotes) do
        if string.find(string.lower(remote.Name), "spin") then
            targetRemote = remote
            break
        end
    end

    if targetRemote then
        SpinTab:CreateParagraph({Title = "Auto Spin Ziel", Content = targetRemote:GetFullName()})
    else
        SpinTab:CreateParagraph({Title = "Auto Spin", Content = "Kein Spin-Remote gefunden, nutze Remotes-Tab."})
    end

    local spinKeywords = {"spin", "wheel", "buy", "reward", "age", "claim"}

    local function isSpinRelated(name)
        local lower = string.lower(name)
        for _, kw in ipairs(spinKeywords) do
            if string.find(lower, kw) then return true end
        end
        return false
    end

    local function fireRemote(remote)
        if remote:IsA("RemoteEvent") then
            pcall(function() remote:FireServer() end)
            return true
        elseif remote:IsA("RemoteFunction") then
            pcall(function() return remote:InvokeServer() end)
            return true
        end
        return false
    end

    for _, remote in ipairs(allRemotes) do
        if isSpinRelated(remote.Name) then
            local r = remote
            RemoteTab:CreateButton({
                Name = "[SPIN] " .. r:GetFullName(),
                Callback = function()
                    fireRemote(r)
                    notify("Remote", r.Name .. " gefeuert")
                end
            })
        end
    end

    for _, remote in ipairs(allRemotes) do
        if not isSpinRelated(remote.Name) then
            local r = remote
            RemoteTab:CreateButton({
                Name = r:GetFullName(),
                Callback = function()
                    fireRemote(r)
                    notify("Remote", r.Name .. " gefeuert")
                end
            })
        end
    end

    Extra:CreateButton({
        Name = "Tsunami Skip",
        Callback = function()
            local touch = workspace:FindFirstChild("TsunamiWin300")
            local root = getRoot()
            if touch and touch:FindFirstChild("Touch") and touch.Touch:FindFirstChild("TouchInterest") and root then
                pcall(function()
                    firetouchinterest(root, touch.Touch, 0)
                    task.wait(0.1)
                    firetouchinterest(root, touch.Touch, 1)
                end)
                notify("Tsunami", "geskippt")
            else
                notify("Tsunami", "TsunamiWin300 nicht gefunden")
            end
        end
    })

    Extra:CreateButton({
        Name = "100% Dragon",
        Callback = function()
            local Event = game:GetService("ReplicatedStorage"):FindFirstChild("RarePetEvent")
            if Event and (Event:IsA("RemoteEvent") or Event:IsA("RemoteFunction")) then
                pcall(function()
                    if Event:IsA("RemoteEvent") then
                        Event:FireServer("Dragon")
                    elseif Event:IsA("RemoteFunction") then
                        Event:InvokeServer("Dragon")
                    end
                    notify("100% Dragon", "Dragon erfolgreich erhalten!")
                end)
            else
                notify("100% Dragon", "RarePetEvent nicht gefunden!")
            end
        end
    })

    task.spawn(function()
        while true do
            task.wait(spinDelay)
            if autoSpin and targetRemote then
                pcall(function() targetRemote:FireServer() end)
            end
        end
    end)

    notify("+1 Age Hub", "geladen")
end)

if not ok then
    warn("+1 Age Hub Fehler: " .. tostring(err))
end
