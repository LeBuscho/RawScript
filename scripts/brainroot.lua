
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Brainrot Auto Farm",
    LoadingTitle = "Brainrot Farm",
    LoadingSubtitle = "Auto Farm",
    ConfigurationSaving = {
        Enabled = false
    }
})

local Tab = Window:CreateTab("Farm", 4483362458)

local Running = {
    Celestial = false,
    Secret = false,
    Rare = false,
    Mythic = false,
    Legendary = false,
    Godly = false,
    Epic = false,
    Common = false,
    Forbidden = false
}

local AutoUpgrade = false
local AutoRebirth = false
local AutoSpeed = false
local AutoCollect = false
local AutoEquipSell = false
local AutoLuckyBlockOpen = false
local AutoReward = false
local AutoSellAll = false
local AutoSpin = false
local AutoEquipBest = false

local PlotNumber = "5"
local SpeedNumber = 1
local UpgradeAmount = 1
local SelectedReward = 7

local GameFolder = workspace:WaitForChild("GameFolder")
local Brainrots = GameFolder:WaitForChild("Brainrots")
local Plots = GameFolder:WaitForChild("Plots")

local Events = ReplicatedStorage:WaitForChild("Events")
local UpgradeEvent = Events:WaitForChild("Upgrade")
local RebirthEvent = Events:WaitForChild("Rebirth")
local SpeedEvent = Events:WaitForChild("Speed")
local EquipBestEvent = Events:WaitForChild("EquipBest")
local SellEvent = Events:WaitForChild("SellDialogue")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local ClaimPlaytimeRewardEvent = Remotes:WaitForChild("ClaimPlaytimeReward")
local SpinEvent = Remotes:WaitForChild("SpinWheel"):WaitForChild("RequestSpin")

local function GetPlayerRoot()
    local character = Player.Character or Player.CharacterAdded:Wait()
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

local function GetTargets(area)
    local folder = Brainrots:FindFirstChild(area)
    if not folder then return {} end
    return folder:GetChildren()
end

local function FarmTarget(target)
    local rootPart = target:FindFirstChild("RootPart", true)
    if not rootPart then return end

    local prompt = rootPart:FindFirstChild("ProximityPrompt")
    if not prompt or not prompt:IsA("ProximityPrompt") or not prompt.Enabled then
        return
    end

    local character, humanoid, playerRoot = GetPlayerRoot()
    if not character or not humanoid or not playerRoot then return end

    local oldCFrame = playerRoot.CFrame
    playerRoot.CFrame = rootPart.CFrame

    task.wait(0.2)

    if prompt.Parent and prompt.Enabled then
        prompt:InputHoldBegin()
        task.wait(math.max(prompt.HoldDuration, 0.1))
        prompt:InputHoldEnd()
    end

    task.wait(0.15)

    if playerRoot.Parent then
        playerRoot.CFrame = oldCFrame
        local forwardDirection = oldCFrame.LookVector
        playerRoot.AssemblyLinearVelocity = Vector3.zero

        local startTime = os.clock()

        while os.clock() - startTime < 1 do
            if not playerRoot.Parent then break end
            humanoid:Move(forwardDirection, false)
            task.wait()
        end

        humanoid:Move(Vector3.zero, false)
    end

    task.wait(0.1)

    if humanoid.Parent then
        humanoid:UnequipTools()
    end
end

local function StartFarm(area)
    task.spawn(function()
        while Running[area] do
            local targets = GetTargets(area)

            for _, target in ipairs(targets) do
                if not Running[area] then break end

                local success, err = pcall(function()
                    FarmTarget(target)
                end)

                if not success then
                    warn(area .. " Farm Fehler:", err)
                end

                task.wait(0.1)
            end

            task.wait(0.2)
        end
    end)
end

local function StartAutoUpgrade()
    task.spawn(function()
        while AutoUpgrade do
            local plot = Plots:FindFirstChild(PlotNumber)

            if plot then
                local places = plot:FindFirstChild("Places")

                if places then
                    local slots = places:GetChildren()

                    table.sort(slots, function(a, b)
                        return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0)
                    end)

                    for _, slot in ipairs(slots) do
                        if not AutoUpgrade then break end

                        local slotNumber = tonumber(slot.Name)

                        if slotNumber then
                            local success, err = pcall(function()
                                UpgradeEvent:InvokeServer(slotNumber, UpgradeAmount)
                            end)

                            if not success then
                                warn("Upgrade Fehler:", err)
                            end

                            task.wait(0.5)
                        end
                    end
                end
            end

            task.wait(1)
        end
    end)
end

local function StartAutoRebirth()
    task.spawn(function()
        while AutoRebirth do
            local success, err = pcall(function()
                RebirthEvent:InvokeServer("Rebirth")
            end)

            if not success then
                warn("Rebirth Fehler:", err)
            end

            task.wait(2)
        end
    end)
end

local function StartAutoSpeed()
    task.spawn(function()
        while AutoSpeed do
            local success, err = pcall(function()
                SpeedEvent:InvokeServer("Speed", SpeedNumber)
            end)

            if not success then
                warn("Speed Fehler:", err)
            end

            task.wait(2)
        end
    end)
end

local function StartAutoCollect()
    task.spawn(function()
        while AutoCollect do
            local plot = Plots:FindFirstChild(PlotNumber)

            if plot then
                local places = plot:FindFirstChild("Places")

                if places then
                    for _, place in ipairs(places:GetChildren()) do
                        if not AutoCollect then break end

                        local claim = place:FindFirstChild("Claim")
                        local touchInterest = claim and claim:FindFirstChild("TouchInterest")

                        if claim and touchInterest then
                            print("Claim gefunden:", place.Name)
                        end

                        task.wait(0.1)
                    end
                end
            end

            task.wait(1)
        end
    end)
end

local function StartAutoEquipSell()
    task.spawn(function()
        while AutoEquipSell do
            local success, err = pcall(function()
                EquipBestEvent:FireServer()
            end)

            if not success then
                warn("Auto Equip/Sell Fehler:", err)
            end

            task.wait(2)
        end
    end)
end

local function FindMagmaLuckyBlock()
    local backpack = Player:FindFirstChildOfClass("Backpack")
    local character = Player.Character

    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.Name == "Magma Lucky Block" then
                return tool
            end
        end
    end

    if character then
        for _, tool in ipairs(character:GetChildren()) do
            if tool:IsA("Tool") and tool.Name == "Magma Lucky Block" then
                return tool
            end
        end
    end

    return nil
end

local function StartAutoLuckyBlockOpen()
    task.spawn(function()
        while AutoLuckyBlockOpen do
            local tool = FindMagmaLuckyBlock()

            if tool then
                local character = Player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")

                if humanoid and tool.Parent ~= character then
                    humanoid:EquipTool(tool)
                    task.wait(0.1)
                end

                if character and tool.Parent == character then
                    local success, err = pcall(function()
                        tool:Activate()
                    end)

                    if not success then
                        warn("Lucky Block Fehler:", err)
                    end
                end
            end

            task.wait(1.2)
        end
    end)
end

local function StartAutoReward()
    task.spawn(function()
        while AutoReward do
            local success, err = pcall(function()
                ClaimPlaytimeRewardEvent:FireServer(SelectedReward)
            end)

            if not success then
                warn("Auto Reward Fehler:", err)
            end

            task.wait(0.5)
        end
    end)
end

local function StartAutoSellAll()
    task.spawn(function()
        while AutoSellAll do
            local success, err = pcall(function()
                SellEvent:InvokeServer("SellAll")
            end)

            if not success then
                warn("Auto Sell All Fehler:", err)
            end

            task.wait(2)
        end
    end)
end

local function StartAutoSpin()
    task.spawn(function()
        while AutoSpin do
            local success, err = pcall(function()
                SpinEvent:FireServer()
            end)

            if not success then
                warn("Auto Spin Fehler:", err)
            end

            task.wait(2)
        end
    end)
end

local function GetCashRate(tool)
    if not tool:IsA("Tool") then return 0 end

    local brainrot = tool:FindFirstChild("Brainrot")
    if not brainrot then return 0 end

    local rootPart = brainrot:FindFirstChild("RootPart")
    if not rootPart then return 0 end

    local brainrotAtt = rootPart:FindFirstChild("BrainrotAtt")
    if not brainrotAtt then return 0 end

    local billboard = brainrotAtt:FindFirstChild("BillboardGui")
    if not billboard then return 0 end

    local cash = billboard:FindFirstChild("Cash")
    if not cash or not cash:IsA("TextLabel") then return 0 end

    local text = cash.Text:lower()
    local number, suffix = text:match("([%d%.,]+)%s*([kmbtq]?)")

    if not number then return 0 end

    number = number:gsub(",", ".")
    local value = tonumber(number)

    if not value then return 0 end

    local multipliers = {
        k = 1e3,
        m = 1e6,
        b = 1e9,
        t = 1e12,
        q = 1e15
    }

    return value * (multipliers[suffix] or 1)
end

local function EquipBestBrainrot()
    local backpack = Player:FindFirstChildOfClass("Backpack")
    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not backpack or not humanoid then return end

    local bestTool = nil
    local bestValue = -1

    local function CheckContainer(container)
        if not container then return end

        for _, tool in ipairs(container:GetChildren()) do
            if tool:IsA("Tool") then
                local cashValue = GetCashRate(tool)

                if cashValue > bestValue then
                    bestValue = cashValue
                    bestTool = tool
                end
            end
        end
    end

    CheckContainer(backpack)
    CheckContainer(character)

    if bestTool then
        if bestTool.Parent == backpack then
            humanoid:EquipTool(bestTool)
        end

        print("Best Brainrot:", bestTool.Name, bestValue)
    else
        warn("Kein Brainrot mit lesbarem Cash-Wert gefunden.")
    end
end

local function StartAutoEquipBest()
    task.spawn(function()
        while AutoEquipBest do
            local success, err = pcall(EquipBestBrainrot)

            if not success then
                warn("Auto Equip Best Fehler:", err)
            end

            task.wait(2)
        end
    end)
end

local Areas = {
    "Celestial",
    "Secret",
    "Rare",
    "Mythic",
    "Legendary",
    "Godly",
    "Epic",
    "Common",
    "Forbidden"
}

for _, area in ipairs(Areas) do
    Tab:CreateToggle({
        Name = "Auto Farm " .. area,
        CurrentValue = false,
        Callback = function(value)
            Running[area] = value

            if value then
                StartFarm(area)
            end
        end
    })
end

Tab:CreateInput({
    Name = "Deine Plot Nummer",
    PlaceholderText = "Plot Nummer eingeben",
    CurrentValue = "5",
    RemoveTextAfterFocusLost = false,
    Callback = function(value)
        local number = tonumber(value)

        if number and number >= 1 and number % 1 == 0 then
            PlotNumber = tostring(number)
        end
    end
})

Tab:CreateDropdown({
    Name = "Upgrade Anzahl",
    Options = {"1x", "2x", "5x"},
    CurrentOption = "1x",
    MultipleOptions = false,
    Callback = function(option)
        local selected = option

        if typeof(option) == "table" then
            selected = option[1]
        end

        local amount = tonumber(string.match(selected, "%d+"))

        if amount == 1 or amount == 2 or amount == 5 then
            UpgradeAmount = amount
        end
    end
})

Tab:CreateToggle({
    Name = "Auto Upgrade All Slots",
    CurrentValue = false,
    Callback = function(value)
        AutoUpgrade = value
        if value then StartAutoUpgrade() end
    end
})

Tab:CreateToggle({
    Name = "Auto Rebirth",
    CurrentValue = false,
    Callback = function(value)
        AutoRebirth = value
        if value then StartAutoRebirth() end
    end
})

Tab:CreateInput({
    Name = "Speed Zahl",
    PlaceholderText = "Speed Zahl eingeben",
    CurrentValue = "1",
    RemoveTextAfterFocusLost = false,
    Callback = function(value)
        local number = tonumber(value)
        if number and number >= 1 and number % 1 == 0 then
            SpeedNumber = number
        end
    end
})

Tab:CreateToggle({
    Name = "Auto Speed",
    CurrentValue = false,
    Callback = function(value)
        AutoSpeed = value
        if value then StartAutoSpeed() end
    end
})

Tab:CreateToggle({
    Name = "Auto Collect",
    CurrentValue = false,
    Callback = function(value)
        AutoCollect = value
        if value then StartAutoCollect() end
    end
})

Tab:CreateToggle({
    Name = "Auto Equip/Sell",
    CurrentValue = false,
    Callback = function(value)
        AutoEquipSell = value
        if value then StartAutoEquipSell() end
    end
})

Tab:CreateToggle({
    Name = "Auto Lucky Block Open",
    CurrentValue = false,
    Callback = function(value)
        AutoLuckyBlockOpen = value
        if value then StartAutoLuckyBlockOpen() end
    end
})

Tab:CreateDropdown({
    Name = "Playtime Reward auswählen",
    Options = {
        "+2 Magma Lucky Blocks",
        "6 Magic Carpet",
        "+2 Spins",
        "100 Coins",
        "+1 Spin",
        "50 Coins",
        "Legendary Lucky Block"
    },
    CurrentOption = "+2 Magma Lucky Blocks",
    MultipleOptions = false,
    Callback = function(option)
        local selected = option
        if typeof(option) == "table" then
            selected = option[1]
        end

        local rewards = {
            ["+2 Magma Lucky Blocks"] = 7,
            ["6 Magic Carpet"] = 6,
            ["+2 Spins"] = 5,
            ["100 Coins"] = 4,
            ["+1 Spin"] = 3,
            ["50 Coins"] = 2,
            ["Legendary Lucky Block"] = 1
        }

        SelectedReward = rewards[selected] or 7
    end
})

Tab:CreateToggle({
    Name = "Auto Claim ausgewählter Reward",
    CurrentValue = false,
    Callback = function(value)
        AutoReward = value
        if value then StartAutoReward() end
    end
})

Tab:CreateToggle({
    Name = "Auto Spin",
    CurrentValue = false,
    Callback = function(value)
        AutoSpin = value
        if value then StartAutoSpin() end
    end
})

Tab:CreateButton({
    Name = "Equip Best Brainrot",
    Callback = function()
        EquipBestBrainrot()
    end
})

Tab:CreateToggle({
    Name = "Auto Equip Best Brainrot",
    CurrentValue = false,
    Callback = function(value)
        AutoEquipBest = value
        if value then StartAutoEquipBest() end
    end
})

Tab:CreateButton({
    Name = "Sell Equipped",
    Callback = function()
        local success, err = pcall(function()
            SellEvent:InvokeServer("SellOne")
        end)

        if not success then
            warn("Sell Equipped Fehler:", err)
        end
    end
})

Tab:CreateToggle({
    Name = "Auto Sell All",
    CurrentValue = false,
    Callback = function(value)
        AutoSellAll = value
        if value then StartAutoSellAll() end
    end
})

Tab:CreateButton({
    Name = "Unload",
    Callback = function()
        for area in pairs(Running) do
            Running[area] = false
        end

        AutoUpgrade = false
        AutoRebirth = false
        AutoSpeed = false
        AutoCollect = false
        AutoEquipSell = false
        AutoLuckyBlockOpen = false
        AutoReward = false
        AutoSellAll = false
        AutoSpin = false
        AutoEquipBest = false

        Rayfield:Destroy()
    end
})
