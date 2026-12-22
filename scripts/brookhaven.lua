
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "ItemSpawn Farm",
    LoadingTitle = "ItemSpawn Farm",
    LoadingSubtitle = "All-in-One",
    ConfigurationSaving = {
        Enabled = false
    }
})

local MainTab = Window:CreateTab("Main", 4483362458)
local ZonesTab = Window:CreateTab("Zones", 4483362458)
local CollectTab = Window:CreateTab("Auto Collect", 4483362458)
local PlaceTab = Window:CreateTab("Auto Place", 4483362458)
local EquipTab = Window:CreateTab("Equip", 4483362458)
local UpgradeTab = Window:CreateTab("Auto Upgrade", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

local Running = false
local UpgradeRunning = false

local SelectedMode = "Zonen"
local SelectedZone = "Alle Zonen"
local SelectedFloor = "Alle Floors"

local UpgradeEvent = ReplicatedStorage
    :WaitForChild("Events")
    :WaitForChild("RequestSlotUpgrade")

local ZoneNames = {
    "Alle Zonen",
    "1", "2", "3", "4", "5", "6",
    "7", "8", "9", "10", "11"
}

local FloorNames = {
    "Alle Floors",
    "Floor1", "Floor2", "Floor3",
    "Floor4", "Floor5", "Floor6", "Floor7"
}

local ModeNames = {
    "Zonen",
    "Floors sammeln",
    "Auto Place",
    "Floors + Zonen"
}

local function GetCharacter()
    return LocalPlayer.Character
end

local function GetRoot()
    local Character = GetCharacter()
    return Character and Character:FindFirstChild("HumanoidRootPart")
end

local function GetHumanoid()
    local Character = GetCharacter()
    return Character and Character:FindFirstChildOfClass("Humanoid")
end

local function TeleportTo(Target)
    local Root = GetRoot()

    if not Root or not Target then
        return false
    end

    local Part = Target:IsA("BasePart")
        and Target
        or Target:FindFirstChildWhichIsA("BasePart", true)

    if not Part then
        return false
    end

    Root.CFrame = Part.CFrame + Vector3.new(0, 3, 0)
    return true
end

local function ReturnToFloor()
    local FloorPart = workspace:FindFirstChild("FloorPart")

    if FloorPart then
        TeleportTo(FloorPart)
    end
end

local function ParseEarnings(Value)
    if typeof(Value) ~= "string" then
        return nil
    end

    local Number, Suffix = Value:lower():match("([%d%.]+)%s*([%a]*)")
    Number = tonumber(Number)

    if not Number then
        return nil
    end

    local Multipliers = {
        k = 1e3,
        m = 1e6,
        b = 1e9,
        t = 1e12,
        q = 1e15
    }

    return Number * (Multipliers[Suffix] or 1)
end

local function GetEarnings(Object)
    if not Object then
        return nil
    end

    local InfoGUI = Object:FindFirstChild("InfoGUI", true)
    local TextLabels = InfoGUI and InfoGUI:FindFirstChild("TextLabels", true)
    local Earnings = TextLabels and TextLabels:FindFirstChild("Earnings", true)

    if not Earnings or not Earnings:IsA("TextLabel") then
        return nil
    end

    if Earnings.Text:match("^%s*$") then
        return nil
    end

    return ParseEarnings(Earnings.Text)
end

local function GetAllTools()
    local Tools = {}
    local Backpack = LocalPlayer:FindFirstChild("Backpack")
    local Character = GetCharacter()

    if Backpack then
        for _, Tool in ipairs(Backpack:GetChildren()) do
            if Tool:IsA("Tool") then
                table.insert(Tools, Tool)
            end
        end
    end

    if Character then
        for _, Tool in ipairs(Character:GetChildren()) do
            if Tool:IsA("Tool") then
                table.insert(Tools, Tool)
            end
        end
    end

    return Tools
end

local function GetBestTool()
    local BestTool
    local BestValue = 0

    for _, Tool in ipairs(GetAllTools()) do
        local Value = GetEarnings(Tool)

        if Value and Value > BestValue then
            BestValue = Value
            BestTool = Tool
        end
    end

    return BestTool, BestValue
end

local function EquipBest()
    local BestTool = GetBestTool()
    local Humanoid = GetHumanoid()

    if BestTool and Humanoid and BestTool.Parent ~= GetCharacter() then
        Humanoid:EquipTool(BestTool)
    end

    return BestTool ~= nil
end

local function GetPrompts(Object)
    local Prompts = {}

    if Object:IsA("ProximityPrompt") then
        table.insert(Prompts, Object)
    end

    for _, Item in ipairs(Object:GetDescendants()) do
        if Item:IsA("ProximityPrompt") then
            table.insert(Prompts, Item)
        end
    end

    return Prompts
end

local function ActivatePrompts(Object)
    for _, Prompt in ipairs(GetPrompts(Object)) do
        if not Running then
            return
        end

        if Prompt.Enabled then
            Prompt:InputHoldBegin()
            task.wait(math.max(Prompt.HoldDuration, 0.1))
            Prompt:InputHoldEnd()
            task.wait(0.2)
        end
    end
end

local function GetZoneFolder(Zone)
    local Spawns = workspace:FindFirstChild("ItemSpawns")
    return Spawns and Spawns:FindFirstChild(tostring(Zone))
end

local function GetZoneTarget(Object)
    if Object:IsA("BasePart") then
        return Object
    end

    return Object:FindFirstChildWhichIsA("BasePart", true)
end

local function FarmZone(Zone)
    local Folder = GetZoneFolder(Zone)

    if not Folder then
        return
    end

    for _, Brainrot in ipairs(Folder:GetChildren()) do
        if not Running then
            return
        end

        local Target = GetZoneTarget(Brainrot)

        if Target then
            TeleportTo(Target)
            task.wait(0.2)
            ActivatePrompts(Brainrot)
            ReturnToFloor()
            task.wait(0.2)
        end
    end
end

local function LoadZone11()
    local Zone10 = GetZoneFolder(10)

    if Zone10 then
        local FirstTarget = Zone10:GetChildren()[1]

        if FirstTarget then
            TeleportTo(FirstTarget)
            task.wait(1)
        end
    end
end

local function FarmZones()
    if SelectedZone == "Alle Zonen" then
        for Zone = 1, 11 do
            if not Running then
                return
            end

            if Zone == 11 then
                LoadZone11()
            end

            FarmZone(Zone)
        end
    elseif SelectedZone == "11" then
        LoadZone11()
        FarmZone(11)
    else
        FarmZone(tonumber(SelectedZone))
    end
end

local function GetPlot()
    return workspace:FindFirstChild("Plot_" .. LocalPlayer.Name)
end

local function GetFloors()
    local Plot = GetPlot()

    if not Plot then
        return {}
    end

    local Floors = {}

    if SelectedFloor == "Alle Floors" then
        for i = 1, 7 do
            local Floor = Plot:FindFirstChild("Floor" .. i)

            if Floor then
                table.insert(Floors, Floor)
            end
        end
    else
        local Floor = Plot:FindFirstChild(SelectedFloor)

        if Floor then
            table.insert(Floors, Floor)
        end
    end

    return Floors
end

local function GetSlots(Floor)
    local SlotsFolder = Floor:FindFirstChild("Slots")

    if not SlotsFolder then
        return {}
    end

    local Slots = SlotsFolder:GetChildren()

    table.sort(Slots, function(A, B)
        return (tonumber(A.Name:match("%d+")) or 0)
            < (tonumber(B.Name:match("%d+")) or 0)
    end)

    return Slots
end

local function CollectFloor(Floor)
    for _, Slot in ipairs(GetSlots(Floor)) do
        if not Running then
            return
        end

        local Target = Slot:FindFirstChild("CollectTouch", true)

        if Target and Target:IsA("BasePart") then
            TeleportTo(Target)
            task.wait(0.2)
        end
    end
end

local function FarmFloors()
    for _, Floor in ipairs(GetFloors()) do
        if not Running then
            return
        end

        CollectFloor(Floor)
    end
end

local function AutoPlaceSlot(Slot)
    if not Running then
        return
    end

    local Spawn = Slot:FindFirstChild("Spawn")
    local VisualItem = Spawn and Spawn:FindFirstChild("VisualItem")

    local SlotValue = GetEarnings(VisualItem)
    local BestTool, BestValue = GetBestTool()

    local IsEmpty = SlotValue == nil
    local IsWorse = SlotValue ~= nil and BestValue > SlotValue

    if not BestTool or (not IsEmpty and not IsWorse) then
        return
    end

    local Target = Slot:FindFirstChild("CollectTouch", true)

    if Target and Target:IsA("BasePart") then
        TeleportTo(Target)
        task.wait(0.2)
        EquipBest()
        task.wait(0.2)

        if Running then
            ActivatePrompts(Slot)
        end
    end
end

local function AutoPlace()
    for _, Floor in ipairs(GetFloors()) do
        if not Running then
            return
        end

        for _, Slot in ipairs(GetSlots(Floor)) do
            if not Running then
                return
            end

            AutoPlaceSlot(Slot)
            task.wait(0.2)
        end
    end
end

local function GetUpgradeData(FloorName, SlotName)
    local Plot = GetPlot()
    local Floor = Plot and Plot:FindFirstChild(FloorName)
    local Slots = Floor and Floor:FindFirstChild("Slots")
    local Slot = Slots and Slots:FindFirstChild(SlotName)
    local UpgradePart = Slot and Slot:FindFirstChild("UpgradePart")
    local UpgradeGUI = UpgradePart and UpgradePart:FindFirstChild("UpgradeGUI")
    local UpgradeButton = UpgradeGUI and UpgradeGUI:FindFirstChild("UpgradeButton")
    local Levels = UpgradeButton and UpgradeButton:FindFirstChild("Levels")

    if not Levels or not Levels:IsA("TextLabel") then
        return nil
    end

    local CurrentLevel, NextLevel = Levels.Text:match("Level%s*(%d+)%s*>%s*Level%s*(%d+)")

    if not CurrentLevel or not NextLevel then
        return nil
    end

    return {
        Current = tonumber(CurrentLevel),
        Next = tonumber(NextLevel),
        Button = UpgradeButton
    }
end

local function GetMoney()
    local Leaderstats = LocalPlayer:FindFirstChild("leaderstats")
    local Money = Leaderstats and Leaderstats:FindFirstChild("Money")

    if not Money then
        return 0
    end

    return tonumber(Money.Value) or ParseEarnings(tostring(Money.Value)) or 0
end

local function GetUpgradeCost(UpgradeButton)
    if not UpgradeButton then
        return nil
    end

    for _, Object in ipairs(UpgradeButton:GetDescendants()) do
        if Object:IsA("TextLabel") or Object:IsA("TextButton") then
            if Object.Name ~= "Levels" then
                local Cost = ParseEarnings(Object.Text)

                if Cost and Cost > 0 then
                    return Cost
                end
            end
        end
    end

    return nil
end

local function GetAllUpgradeSlots()
    local UpgradeSlots = {}

    for _, Floor in ipairs(GetFloors()) do
        for _, Slot in ipairs(GetSlots(Floor)) do
            local Data = GetUpgradeData(Floor.Name, Slot.Name)

            if Data then
                table.insert(UpgradeSlots, {
                    FloorName = Floor.Name,
                    SlotName = Slot.Name,
                    Level = Data.Current,
                    NextLevel = Data.Next,
                    Button = Data.Button
                })
            end
        end
    end

    return UpgradeSlots
end

local function UpgradeSlot(FloorName, SlotName)
    if not UpgradeRunning then
        return false
    end

    local Data = GetUpgradeData(FloorName, SlotName)

    if not Data then
        return false
    end

    local Cost = GetUpgradeCost(Data.Button)

    if not Cost then
        return false
    end

    if GetMoney() < Cost then
        return false
    end

    UpgradeEvent:FireServer(FloorName, SlotName)
    task.wait(0.5)

    return true
end

local function AutoUpgrade()
    while UpgradeRunning do
        local Slots = GetAllUpgradeSlots()

        if #Slots == 0 then
            task.wait(1)
            continue
        end

        local LowestLevel = math.huge
        local HighestLevel = 0

        for _, Slot in ipairs(Slots) do
            LowestLevel = math.min(LowestLevel, Slot.Level)
            HighestLevel = math.max(HighestLevel, Slot.Level)
        end

        if LowestLevel >= HighestLevel then
            task.wait(1)
            continue
        end

        local UpgradedSomething = false

        for _, Slot in ipairs(Slots) do
            if not UpgradeRunning then
                return
            end

            if Slot.Level == LowestLevel then
                local CurrentData = GetUpgradeData(
                    Slot.FloorName,
                    Slot.SlotName
                )

                if CurrentData and CurrentData.Current < HighestLevel then
                    local Success = UpgradeSlot(
                        Slot.FloorName,
                        Slot.SlotName
                    )

                    if Success then
                        UpgradedSomething = true
                    end
                end
            end
        end

        if not UpgradedSomething then
            task.wait(1)
        end
    end
end

local function RunFarm()
    if SelectedMode == "Zonen" then
        FarmZones()
    elseif SelectedMode == "Floors sammeln" then
        FarmFloors()
    elseif SelectedMode == "Auto Place" then
        AutoPlace()
    elseif SelectedMode == "Floors + Zonen" then
        FarmFloors()

        if Running then
            FarmZones()
        end
    end
end

MainTab:CreateDropdown({
    Name = "Farm-Modus",
    Options = ModeNames,
    CurrentOption = {"Zonen"},
    MultipleOptions = false,
    Callback = function(Option)
        SelectedMode = typeof(Option) == "table" and Option[1] or Option
    end
})

MainTab:CreateButton({
    Name = "Farm Start",
    Callback = function()
        if Running then
            return
        end

        Running = true

        task.spawn(function()
            while Running do
                RunFarm()
                task.wait(0.3)
            end
        end)
    end
})

MainTab:CreateButton({
    Name = "Farm Stop",
    Callback = function()
        Running = false
    end
})

ZonesTab:CreateDropdown({
    Name = "Zone auswählen",
    Options = ZoneNames,
    CurrentOption = {"Alle Zonen"},
    MultipleOptions = false,
    Callback = function(Option)
        SelectedZone = typeof(Option) == "table" and Option[1] or Option
    end
})

ZonesTab:CreateButton({
    Name = "Zonen-Farm starten",
    Callback = function()
        if Running then
            return
        end

        Running = true

        task.spawn(function()
            while Running do
                FarmZones()
                task.wait(0.3)
            end
        end)
    end
})

CollectTab:CreateButton({
    Name = "Auto Collect starten",
    Callback = function()
        if Running then
            return
        end

        Running = true

        task.spawn(function()
            while Running do
                FarmFloors()
                task.wait(0.3)
            end
        end)
    end
})

PlaceTab:CreateButton({
    Name = "Auto Place starten",
    Callback = function()
        if Running then
            return
        end

        Running = true

        task.spawn(function()
            while Running do
                AutoPlace()
                task.wait(0.3)
            end
        end)
    end
})

EquipTab:CreateButton({
    Name = "Equip Best",
    Callback = function()
        EquipBest()
    end
})

UpgradeTab:CreateButton({
    Name = "Auto Upgrade Start",
    Callback = function()
        if UpgradeRunning then
            return
        end

        UpgradeRunning = true
        task.spawn(AutoUpgrade)
    end
})

UpgradeTab:CreateButton({
    Name = "Auto Upgrade Stop",
    Callback = function()
        UpgradeRunning = false
    end
})

SettingsTab:CreateDropdown({
    Name = "Floor auswählen",
    Options = FloorNames,
    CurrentOption = {"Alle Floors"},
    MultipleOptions = false,
    Callback = function(Option)
        SelectedFloor = typeof(Option) == "table" and Option[1] or Option
    end
})

Rayfield:Notify({
    Title = "ItemSpawn Farm",
    Content = "Alle Tabs inklusive Auto Upgrade geladen.",
    Duration = 5
})

game:GetService("CoreGui").RobloxGui["CoreScripts/NetworkPause"]:Destroy()
