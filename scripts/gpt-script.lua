local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Hub = {
    Version = "4.3.0",
    Connections = {},
    Toggles = {},
    ESPObjects = {},
    ActiveObjects = {},
    TargetPlayer = nil,
    SavedWalkSpeed = nil,
    SavedJumpPower = nil,
    SelectedProp = "Blocks",
    SelectedHouseLot = 1,
    SelectedFireColor = "White",
    SelectedDupeItem = "Equipped Tool",
    DupeAmount = 25,
    OrbitAngle = 0,
    OrbitRadius = 6,
    OrbitSpeed = 4,
    OutfitTargetName = nil,
    SelectedVehicleName = nil,
}

local DISCORD_LINK = "https://join.zerohub.cc/"

for _, p in ipairs({CoreGui, (gethui and gethui())}) do
    if p then
        for _, c in ipairs(p:GetChildren()) do
            if c.Name == "WindUI" or c.Name:sub(1, 7) == "WindUI/" or c.Name == "Rayfield" or c.Name:sub(1, 8) == "Rayfield" then
                pcall(function() c:Destroy() end)
            end
        end
    end
end

local function notifyFallback(title, content, duration)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title or "Brookhaven Hub",
            Text = content or "",
            Duration = duration or 5,
        })
    end)
end

local RemoteResolver = {
    cache = {},
    rawMap = {
        Tool          = {"Tool"},
        ClearTools    = {"CleaTool", "ClearTools"},
        RPNameText    = {"RPNamTexT", "RPNamText", "RPNamTex"},
        RPNameColor   = {"RPNamColor", "RPNamColo"},
        AvatarUpdate  = {"UpdatAvata", "UpdateAvatar", "UpdatAvatar"},
        BabyFollow    = {"BabFollo", "BabyFollow"},
        Car           = {"Car"},
        PlayersCar    = {"PlayersCar", "PlayersCars"},
        PlayersHouse  = {"PlayersHouse", "PlayersHouses"},
        RPHouseEvent  = {"RPHouseEvent", "RPHousEven"},
        RPHouseColor  = {"RPHouseEventColor", "RPHousEvenColo"},
        PlayerTrigger = {"PlayerTriggerEvent", "PlayeTriggerEvent"},
        Props         = {"Props"},
    },
}

local function cleanRemoteName(s)
    return (s:gsub("%d", ""))
end

function RemoteResolver:scan()
    local folder = ReplicatedStorage:FindFirstChild("RE")
    if not folder then
        for _, f in ipairs(ReplicatedStorage:GetChildren()) do
            if #f:GetChildren() > 5 and (f:FindFirstChildOfClass("RemoteEvent") or f:FindFirstChildOfClass("RemoteFunction")) then
                folder = f
                break
            end
        end
    end
    if not folder then return false end
    local found = {}
    for _, obj in ipairs(folder:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            local clean = cleanRemoteName(obj.Name)
            if not found[clean] or obj:IsA("RemoteFunction") then
                found[clean] = obj
            end
        end
    end
    for key, candidates in pairs(self.rawMap) do
        for _, candidate in ipairs(candidates) do
            if found[candidate] then
                self.cache[key] = found[candidate]
                break
            end
        end
    end
    return true
end

function RemoteResolver:get(key)
    local r = self.cache[key]
    if r and r.Parent then return r end
    self:scan()
    return self.cache[key]
end

function RemoteResolver:statusReport()
    self:scan()
    local found, missing = {}, {}
    for key in pairs(self.rawMap) do
        if self.cache[key] then
            table.insert(found, key)
        else
            table.insert(missing, key)
        end
    end
    return found, missing
end

RemoteResolver:scan()

local function requestFunc(...)
    if type(request) == "function" then return request(...) end
    if type(http_request) == "function" then return http_request(...) end
    if type(syn) == "table" and type(syn.request) == "function" then return syn.request(...) end
    if type(http) == "table" and type(http.request) == "function" then return http.request(...) end
    return nil
end

local function fetchSource(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and #res > 1000 then return res end
    if requestFunc then
        local ok2, res2 = pcall(requestFunc, { Url = url, Method = "GET" })
        if ok2 and type(res2) == "table" and type(res2.Body) == "string" and #res2.Body > 1000 then
            return res2.Body
        end
    end
    return nil
end

local libLog = { tried = {}, lastInfo = "nichts versucht" }

local function tryLoadLib(url)
    table.insert(libLog.tried, url)
    libLog.lastInfo = url .. " -> Download..."
    local src = fetchSource(url)
    if not src then
        libLog.lastInfo = url .. " -> Download fehlgeschlagen"
        return nil
    end
    local loadOk, lib = pcall(function() return loadstring(src)() end)
    if loadOk and type(lib) == "table" and type(lib.CreateWindow) == "function" then
        libLog.lastInfo = url .. " -> OK"
        return lib
    end
    if loadOk and type(lib) == "table" and type(lib.CreateWindow) == "function" then
        libLog.lastInfo = url .. " -> OK"
        return lib
    end
    libLog.lastInfo = url .. " -> lib ungueltig"
    return nil
end

local Rayfield
do
    local endpoints = {
        "https://sirius.menu/rayfield",
        "https://raw.githubusercontent.com/sirius-menu/rayfield/main/source.lua",
        "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua",
        "https://sirius.menu/gen2",
        "https://github.com/SiriusSoftwareLtd/rayfield-gen2/releases/latest/download/bundled.luau",
        "https://raw.githubusercontent.com/SiriusSoftwareLtd/rayfield-gen2/main/bundled.luau",
    }
    for _, url in ipairs(endpoints) do
        Rayfield = tryLoadLib(url)
        if Rayfield then break end
    end
end

if not Rayfield then
    notifyFallback("Brookhaven Hub FEHLER", "UI konnte nicht geladen werden!", 10)
    error("[BH Hub] UI-Library fehlgeschlagen: " .. table.concat(libLog.tried, " | "), 0)
end

notifyFallback("Brookhaven Hub", "UI geladen: " .. libLog.lastInfo, 4)

local Window

local function notify(title, content, duration)
    local data = {
        Title = title or "Brookhaven Hub",
        Content = content or "",
        Duration = duration or 2.5,
    }
    local done = false
    pcall(function()
        if Window and Window.Notify then
            Window:Notify(data)
            done = true
        end
    end)
    if not done then
        pcall(function()
            if Rayfield and Rayfield.Notify then Rayfield:Notify(data) end
        end)
    end
    if not done then
        notifyFallback(title, content, duration)
    end
end

local function getPlayerList()
    local names = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(names, player.Name)
        end
    end
    table.sort(names)
    if #names == 0 then table.insert(names, "None") end
    return names
end

local function getPlayerByName(name)
    if not name or name == "" or name == "None" then return nil end
    return Players:FindFirstChild(name)
end

local CurrentChar = LocalPlayer.Character
local CurrentHRP = CurrentChar and (CurrentChar:FindFirstChild("HumanoidRootPart") or CurrentChar:FindFirstChild("Torso"))
local CurrentHum = CurrentChar and CurrentChar:FindFirstChildOfClass("Humanoid")

LocalPlayer.CharacterAdded:Connect(function(char)
    CurrentChar = char
    CurrentHRP = char:WaitForChild("HumanoidRootPart", 5) or char:FindFirstChild("Torso")
    CurrentHum = char:WaitForChild("Humanoid", 5)
    task.wait(0.2)
    if CurrentHum then
        if Hub.SavedWalkSpeed then CurrentHum.WalkSpeed = Hub.SavedWalkSpeed end
        if Hub.SavedJumpPower then CurrentHum.JumpPower = Hub.SavedJumpPower end
        if Hub.Toggles.AntiSeat then CurrentHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end
    end
end)

local function getChar(player)
    if not player or player == LocalPlayer then
        if not CurrentChar or not CurrentChar.Parent then
            CurrentChar = LocalPlayer.Character
        end
        return CurrentChar
    end
    return player.Character
end

local function getHRP(player)
    if not player or player == LocalPlayer then
        if not CurrentHRP or not CurrentHRP.Parent then
            local char = getChar()
            CurrentHRP = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
        end
        return CurrentHRP
    end
    local char = getChar(player)
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
end

local function getHum(player)
    if not player or player == LocalPlayer then
        if not CurrentHum or not CurrentHum.Parent then
            local char = getChar()
            CurrentHum = char and char:FindFirstChildOfClass("Humanoid")
        end
        return CurrentHum
    end
    local char = getChar(player)
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function teleportTo(cf)
    local hrp = getHRP()
    if hrp then
        hrp.CFrame = typeof(cf) == "Vector3" and CFrame.new(cf) or cf
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

local function fireRemote(key, ...)
    local r = RemoteResolver:get(key)
    if not r then
        RemoteResolver:scan()
        r = RemoteResolver.cache[key]
    end
    if r then
        pcall(function() r:FireServer(...) end)
        return true
    end
    return false
end

local function invokeRemote(key, ...)
    local r = RemoteResolver:get(key)
    if not r then
        RemoteResolver:scan()
        r = RemoteResolver.cache[key]
    end
    if r then
        local ok, res = pcall(function() return r:InvokeServer(...) end)
        return ok, res
    end
    return false, nil
end

local function equipToolByName(name, count)
    count = count or 1
    for _ = 1, count do
        task.spawn(function()
            invokeRemote("Tool", "PickingTools", name)
        end)
    end
end

local function spawnProp(propName, cf, count)
    count = count or 1
    for _ = 1, count do
        fireRemote("Props", propName, cf)
    end
end

local SECRET_WAYPOINTS = {
    ["Secret Beach"] = Vector3.new(-279.0, 22.0, 1116.0),
    ["Secret Underground"] = Vector3.new(505.0, -75.0, 143.0),
    ["Secret Location 1"] = Vector3.new(223.2, -37.6, -153.5),
    ["Secret 2 (Mansion)"] = Vector3.new(-350.3, 45.4, -123.7),
    ["Secret 3 (Police Station)"] = Vector3.new(-151.8, 22.6, 7.8),
    ["Secret Room (Workshop)"] = Vector3.new(0.0, 4.0, -495.0),
    ["Secret Bunker"] = Vector3.new(-343.0, 4.0, -613.0),
    ["Limbo Platform"] = Vector3.new(18.0, -28.8, -61.8),
    ["X-Ray Room"] = Vector3.new(-349.0, 4.4, 98.0),
    ["Inside X-Ray"] = Vector3.new(-57.2, -11.8, 109.7),
    ["Under Boat"] = Vector3.new(-108.2, 0.3, 873.8),
    ["Under Spawn"] = Vector3.new(-26.0, -8.5, 14.0),
}

local TOWN_WAYPOINTS = {
    ["Spawn / Plaza"] = Vector3.new(-33.0, 4.0, -30.0),
    ["Police Station"] = Vector3.new(-150.0, 4.0, 30.0),
    ["Hospital"] = Vector3.new(-290.0, 4.0, 50.0),
    ["Bank"] = Vector3.new(-14.0, 4.0, 175.0),
    ["School"] = Vector3.new(-260.0, 4.0, 260.0),
    ["Airport"] = Vector3.new(380.0, 4.0, -200.0),
    ["Gas Station"] = Vector3.new(-20.0, 4.0, -320.0),
    ["Arcade"] = Vector3.new(160.0, 4.0, -80.0),
    ["Cemetery"] = Vector3.new(110.0, 4.0, 380.0),
    ["Fire Station"] = Vector3.new(140.0, 4.0, 110.0),
    ["Daycare"] = Vector3.new(170.0, 4.0, 230.0),
    ["Motel"] = Vector3.new(-180.0, 4.0, -140.0),
}

local FLAME_PALETTES = {
    White  = { Color = Color3.fromRGB(255, 255, 255), Secondary = Color3.fromRGB(180, 180, 180) },
    Orange = { Color = Color3.fromRGB(255, 120, 20),  Secondary = Color3.fromRGB(200, 50, 0) },
    Green  = { Color = Color3.fromRGB(40, 255, 60),   Secondary = Color3.fromRGB(0, 160, 20) },
    Blue   = { Color = Color3.fromRGB(20, 160, 255),  Secondary = Color3.fromRGB(0, 70, 200) },
    Purple = { Color = Color3.fromRGB(190, 50, 255),  Secondary = Color3.fromRGB(110, 0, 160) },
    Dark   = { Color = Color3.fromRGB(20, 20, 20),    Secondary = Color3.fromRGB(5, 5, 5) },
}

local AUDIO_TRACKS = {
    ["Drift Phonk"] = 1843559048,
    ["Hardstyle Bass"] = 1837135064,
    ["Midnight Drive"] = 1843404009,
    ["Chill Echoes"] = 1843493489,
    ["Vibe Beat"] = 1843423456,
    ["Cyber City"] = 1842884920,
}

local ALL_GAME_TOOLS = {
    "AA-12", "AUG", "AmberStaff", "Apple", "AppleGreen", "Axe", "BabyBottle", "BabyBoy",
    "BabyGirl", "BabyHippo", "BabyMonkey", "BabyRattle", "Balloon", "Banana", "Baseball",
    "Basketball", "Baton", "Beaker", "Binocks", "Bloxaide", "BlueRaptorSoftToy", "Bomb",
    "Book", "Boombox", "BottledWater", "Bouquet", "Bow", "Box", "BoxOfChocolates",
    "BreakfestPlate1", "BrushAndPalette", "Bucket", "BurgerTray", "Burrito", "CakePink",
    "Camcorder", "Candle", "CandyBasket", "Cannon", "CarryOn", "CatWand", "Chainsaw", "ChainSaw",
    "ChineseTray", "ChipsGreen", "ChipsRed", "ChocolateBar", "ClapperBoard", "CleaningTrolley",
    "ClipBoard", "Coke", "Cones", "CookieChip", "CottonCandyPurple", "CreditCardBoy",
    "CreditCardGirl", "Crutches", "Cuffs", "Cupcake", "DSLR Camera", "DessertTray",
    "DinnerPlate1", "DinnerPlate2", "DinnerPlate3", "Donut", "DrumSticks", "DuffelBag",
    "ElectricGuitar", "EmergencyButton", "Envelope", "FireExtinguisher", "FireX",
    "FireworksBasket", "FishingRod", "Flashlight", "FlowerPot", "FoamFinger", "FoodCart",
    "FoodTray", "Football", "FrapMint", "FrapStrawberry", "GiftBag", "GlendaWand",
    "GlowingBatons", "GoldBar", "GrapplingHook", "Guda", "Guitar", "Hamburger", "Hammer",
    "Hershey", "HorseBrush", "HotDog", "Icecream", "KeyFab", "Knife", "Ladder",
    "Laptop", "LaserGun", "LaundryBasket", "Letter", "Lollipop", "LunchPlate1",
    "MagnifyingGlass", "MarshmallowStick", "MedicalBag", "MedicalGloves", "Microphone",
    "Milk", "Mocha", "MoneyBag", "Mop", "MuffinBlueBerry", "Mug", "NailGun", "Newspaper",
    "PaintBrush", "PaintRoller", "Pancakes", "PaperBag", "Parachute", "PetFoodBowl",
    "Pizza", "PizzaBox", "Popcorn", "Popsicle", "Present", "Pretzel", "PrisonTray",
    "PropMaker", "RadarGun", "Rake", "Reeses", "Ribbon", "Roses", "Sandwich", "Saucepan",
    "SchoolBag", "Scissors", "Scrubs", "Shield", "ShotPBlue", "Shovel", "Sign", "Skateboard",
    "SleepingBag", "SmokeGrenade", "Snowball", "SnowballCannon", "Snowboard", "SoccerBall",
    "Spatula", "Stethoscope", "StopSign", "Stretcher", "Suitcase", "Syringe", "Taco",
    "TakeOut", "TakeOutHappyBurger", "TakeOutPizza", "TapeMeasure", "Taser", "Tea",
    "TeddyBear", "TennisRacket", "Thermos", "Ticket", "Toast", "ToolBox", "Toothbrush",
    "Torch", "Towel", "ToyCar", "TrashBag", "Umbrella", "UraniumRod", "Vacuum", "Vase",
    "Wagon", "WalkieTalkie", "WaterBottle", "WaterGun", "WateringCan", "Weights",
    "Wheelchair", "Whip", "Winchester", "WineGlass", "Wrench", "YummyBread"
}

local TROLL_PROPS = {
    "Couch", "Table", "Chair", "BigCrate", "Crate", "Box", "Tree", "Rock", "Bench",
    "Fence", "Wall", "Bed", "Shelf", "Lamp", "Fountain", "Fireplace", "TV", "Barrel",
    "Barrier", "BigWall", "Snowman", "Trampoline", "PizzaBox", "Cones", "Sign",
}

local function createWindowSafe()
    local configs = {
        {
            Name = "Brookhaven Hub",
            Subtitle = "v" .. Hub.Version .. " | by CoolStudios",
            Theme = "Amethyst",
            sidebarLayout = true,
            sidebarConfig = {
                minimized = false,
                toggleKeybind = Enum.KeyCode.LeftAlt,
            },
        },
        {
            Name = "Brookhaven Hub",
            Subtitle = "v" .. Hub.Version .. " | by CoolStudios",
            Theme = "Amethyst",
        },
        {
            Name = "Brookhaven Hub",
            LoadingTitle = "Brookhaven Hub",
            LoadingSubtitle = "v" .. Hub.Version,
            Theme = "Amethyst",
        },
        {
            Name = "Brookhaven Hub",
        },
    }
    for _, cfg in ipairs(configs) do
        local ok, win = pcall(function() return Rayfield:CreateWindow(cfg) end)
        if ok and win then
            if not win.Destroy then
                function win:Destroy()
                    if self.Unload then self:Unload() end
                end
            end
            return win
        end
    end
    error("Rayfield Window konnte nicht erstellt werden", 0)
end

Window = createWindowSafe()

local function wrapTab(rawTab)
    local wrapped = {}

    function wrapped:Button(props)
        props = props or {}
        return rawTab:CreateButton({
            Name = props.Title or props.Name or "Button",
            Description = props.Desc or props.Description,
            Callback = props.Callback,
        })
    end

    function wrapped:Toggle(props)
        props = props or {}
        local defVal = false
        if type(props.Value) == "boolean" then
            defVal = props.Value
        elseif type(props.Default) == "boolean" then
            defVal = props.Default
        elseif type(props.CurrentValue) == "boolean" then
            defVal = props.CurrentValue
        end
        local ctrl = rawTab:CreateToggle({
            Name = props.Title or props.Name or "Toggle",
            Description = props.Desc or props.Description,
            Value = defVal,
            CurrentValue = defVal,
            Callback = function(val)
                if typeof(val) == "boolean" then
                    props.Callback(val)
                elseif type(val) == "boolean" then
                    props.Callback(val)
                else
                    props.Callback(defVal)
                end
            end,
        })
        if ctrl and not ctrl.Set then
            function ctrl:Set(val, skipCallback)
                if type(val) ~= "boolean" then val = not not val end
                pcall(function() ctrl.SetValue and ctrl:SetValue(val) end)
            end
        end
        if ctrl and not ctrl.SetValue then
            ctrl.SetValue = ctrl.Set
        end
        return ctrl
    end

    function wrapped:Slider(props)
        props = props or {}
        local minVal = 0
        local maxVal = 100
        local defVal
        local stepVal = props.Step or props.Increment or 1
        if type(props.Range) == "table" then
            minVal = tonumber(props.Range[1]) or 0
            maxVal = tonumber(props.Range[2]) or 100
        elseif type(props.Value) == "table" then
            minVal = tonumber(props.Value.Min) or tonumber(props.Value[1]) or 0
            maxVal = tonumber(props.Value.Max) or tonumber(props.Value[2]) or 100
            defVal = tonumber(props.Value.Default)
            stepVal = props.Value.Increment or stepVal
        end
        if defVal == nil and type(props.Value) == "number" then
            defVal = props.Value
        end
        if defVal == nil then
            defVal = tonumber(props.Default) or tonumber(props.CurrentValue) or minVal
        end
        return rawTab:CreateSlider({
            Name = props.Title or props.Name or "Slider",
            Description = props.Desc or props.Description,
            Range = { minVal, maxVal },
            Increment = stepVal,
            Value = defVal,
            CurrentValue = defVal,
            Callback = props.Callback,
        })
    end

    function wrapped:Dropdown(props)
        props = props or {}
        local opts = props.Values or props.Options or {}
        local defVal = props.Value
        if defVal == nil then defVal = props.Default end
        if defVal == nil then defVal = props.CurrentOption end
        if defVal == nil and type(opts) == "table" and opts[1] ~= nil then
            defVal = opts[1]
        end
        local ctrl = rawTab:CreateDropdown({
            Name = props.Title or props.Name or "Dropdown",
            Description = props.Desc or props.Description,
            Options = type(opts) == "table" and opts or {},
            Value = defVal,
            CurrentOption = defVal,
            MultiSelect = props.MultiSelect or false,
            Callback = function(val)
                props.Callback(type(val) == "table" and (val[1] or val) or val)
            end,
        })
        if ctrl and not ctrl.Select and ctrl.Set then
            ctrl.Select = ctrl.Set
        end
        if ctrl and not ctrl.SetValue and ctrl.Set then
            ctrl.SetValue = ctrl.Set
        end
        return ctrl
    end

    function wrapped:Input(props)
        props = props or {}
        return rawTab:CreateInput({
            Name = props.Title or props.Name or "Input",
            Placeholder = props.Placeholder or props.PlaceholderText or "",
            Numeric = props.Numeric or false,
            Value = props.Value or props.Default or "",
            CurrentValue = props.Value or props.Default or "",
            Callback = props.Callback,
        })
    end

    function wrapped:Section(props)
        props = props or {}
        pcall(function()
            rawTab:CreateSection({ Name = props.Title or props.Name or "Section" })
        end)
    end

    function wrapped:Paragraph(props)
        props = props or {}
        local name = props.Title or props.Name or ""
        local text = props.Desc or props.Text or props.Content or ""
        local ok, ctrl = pcall(function()
            return rawTab:CreateText({ Name = name, Text = text })
        end)
        if not ok or not ctrl then
            ok, ctrl = pcall(function()
                return rawTab:CreateParagraph({ Title = name, Content = text })
            end)
        end
        if ctrl and not ctrl.SetDesc then
            function ctrl:SetDesc(desc)
                pcall(function() self:Set(tostring(desc or "")) end)
            end
        end
        return ctrl
    end

    function wrapped:ColorPicker(props)
        if type(rawTab.CreateColorPicker) == "function" then
            return rawTab:CreateColorPicker(props or {})
        end
        return nil
    end

    function wrapped:Select()
        pcall(function() if rawTab.Select then rawTab:Select() end end)
    end

    setmetatable(wrapped, { __index = rawTab })
    return wrapped
end

local function createTab(props)
    local raw
    local ok = pcall(function()
        raw = Window:CreateTab({
            Name = props.Title or props.Name or "Tab",
            Icon = props.Icon or props.icon,
        })
    end)
    if not ok or not raw then
        pcall(function()
            raw = Window:CreateTab(props.Title or props.Name or "Tab", props.Icon)
        end)
    end
    return wrapTab(raw)
end

local Tabs = {
    Dashboard = createTab({ Title = "Dashboard", Icon = "home" }),
    Player = createTab({ Title = "Player", Icon = "user" }),
    Teleports = createTab({ Title = "Teleports", Icon = "map-pin" }),
    Items = createTab({ Title = "Items & Dupe", Icon = "package" }),
    Vehicles = createTab({ Title = "Vehicles", Icon = "car" }),
    Target = createTab({ Title = "Target & Troll", Icon = "crosshair" }),
    Trolls = createTab({ Title = "Trolls & Props", Icon = "bomb" }),
    Family = createTab({ Title = "Family & Baby", Icon = "heart" }),
    House = createTab({ Title = "House", Icon = "lock" }),
    Visuals = createTab({ Title = "Visuals & ESP", Icon = "eye" }),
    Outfits = createTab({ Title = "Outfits", Icon = "shirt" }),
    Music = createTab({ Title = "Music", Icon = "music" }),
    Hover = createTab({ Title = "Hover", Icon = "cloud" }),
    World = createTab({ Title = "World", Icon = "sun" }),
    Protection = createTab({ Title = "Protection", Icon = "shield" }),
    Settings = createTab({ Title = "Settings", Icon = "settings" }),
}

pcall(function() Tabs.Dashboard:Select() end)

Tabs.Dashboard:Button({
    Title = "Copy Discord",
    Desc = "Kopiert den Invite-Link in die Zwischenablage",
    Callback = function()
        local clip = setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set)
        if clip then
            pcall(clip, DISCORD_LINK)
            notify("Discord", "Invite-Link kopiert")
        else
            notify("Clipboard", "Zwischenablage nicht unterstuetzt")
        end
    end,
})

Tabs.Dashboard:Section({ Title = "Server Info" })

local StatsCard = Tabs.Dashboard:Paragraph({
    Title = "Network & Server Status",
    Desc = "Lade Ping und Spieler...",
})

task.spawn(function()
    while task.wait(2.5) do
        local ok, text = pcall(function()
            local ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString():match("%d+") or 0)
            local fps = math.floor(Workspace:GetRealPhysicsFPS())
            local players = #Players:GetPlayers()
            return string.format("Players: %d/32  |  Ping: %d ms  |  FPS: %d", players, ping, fps)
        end)
        if ok and text and StatsCard then
            pcall(function() StatsCard:SetDesc(text) end)
        end
    end
end)

Tabs.Dashboard:Section({ Title = "Server Options" })

Tabs.Dashboard:Button({
    Title = "Rejoin Server",
    Callback = function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end,
})

Tabs.Dashboard:Button({
    Title = "Server Hop",
    Callback = function()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local success, result = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(url))
        end)
        if success and result and result.data then
            for _, s in ipairs(result.data) do
                if s.playing < s.maxPlayers and s.id ~= game.JobId then
                    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                    return
                end
            end
        end
        notify("Server Hop", "Kein anderer Server gefunden")
    end,
})

Tabs.Dashboard:Section({ Title = "CFrame Tools" })

Tabs.Dashboard:Button({
    Title = "Meine Position kopieren",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            local posStr = string.format("%.2f, %.2f, %.2f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z)
            local clip = setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set)
            if clip then
                pcall(clip, posStr)
                notify("CFrame", "Position kopiert: " .. posStr)
            else
                notify("Clipboard", "Zwischenablage nicht unterstuetzt")
            end
        end
    end,
})

local savedCFString = nil
Tabs.Dashboard:Input({
    Title = "Positions-Input (X, Y, Z)",
    Placeholder = "z.B. 10, 20, 30",
    Value = "",
    Callback = function(val)
        savedCFString = val
    end,
})

Tabs.Dashboard:Button({
    Title = "Zu Position teleportieren",
    Callback = function()
        if not savedCFString or savedCFString == "" then notify("CFrame", "Erst Koordinaten eingeben") return end
        local x, y, z = savedCFString:match("([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)")
        x, y, z = tonumber(x), tonumber(y), tonumber(z)
        if x and y and z then
            teleportTo(Vector3.new(x, y, z))
            notify("CFrame", "Teleportiert")
        else
            notify("CFrame", "Ungueltiges Format (z.B. 10, 20, 30)")
        end
    end,
})

Tabs.Player:Section({ Title = "Movement" })

Tabs.Player:Slider({
    Title = "WalkSpeed",
    Desc = "Laufgeschwindigkeit anpassen",
    Value = { Min = 16, Max = 250, Default = 16 },
    Callback = function(val)
        Hub.SavedWalkSpeed = val
        local hum = getHum()
        if hum then hum.WalkSpeed = val end
    end,
})

Tabs.Player:Slider({
    Title = "JumpPower",
    Desc = "Sprungkraft anpassen",
    Value = { Min = 50, Max = 300, Default = 50 },
    Callback = function(val)
        Hub.SavedJumpPower = val
        local hum = getHum()
        if hum then hum.JumpPower = val end
    end,
})

Tabs.Player:Slider({
    Title = "Gravity",
    Desc = "Gravitation anpassen (Standard 196.2)",
    Value = { Min = 0, Max = 400, Default = 196.2 },
    Callback = function(val)
        Workspace.Gravity = val
    end,
})

Tabs.Player:Slider({
    Title = "Field of View",
    Desc = "Kamera-Sichtfeld (Standard 70)",
    Value = { Min = 30, Max = 120, Default = 70 },
    Callback = function(val)
        Camera.FieldOfView = val
    end,
})

Tabs.Player:Button({
    Title = "WalkSpeed zuruecksetzen",
    Callback = function()
        Hub.SavedWalkSpeed = 16
        local hum = getHum()
        if hum then hum.WalkSpeed = 16 end
        notify("Player", "WalkSpeed zurueckgesetzt")
    end,
})

Tabs.Player:Button({
    Title = "JumpPower zuruecksetzen",
    Callback = function()
        Hub.SavedJumpPower = 50
        local hum = getHum()
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = 50
        end
        notify("Player", "JumpPower zurueckgesetzt")
    end,
})

Tabs.Player:Section({ Title = "Animationen" })

Tabs.Player:Toggle({
    Title = "Spin",
    Desc = "Dreht den Charakter dauerhaft",
    Value = false,
    Callback = function(state)
        Hub.Toggles.Spin = state
        if state then
            Hub.Connections.Spin = RunService.RenderStepped:Connect(function()
                local hrp = getHRP()
                if hrp and not hrp.Anchored then
                    hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(6), 0)
                end
            end)
        else
            if Hub.Connections.Spin then
                Hub.Connections.Spin:Disconnect()
                Hub.Connections.Spin = nil
            end
        end
    end,
})

local emoteInputValue = ""
Tabs.Player:Input({
    Title = "Emote / Animations ID",
    Placeholder = "rbxassetid:// ID",
    Value = "",
    Callback = function(val)
        emoteInputValue = val
    end,
})

Tabs.Player:Button({
    Title = "Custom Emote abspielen",
    Callback = function()
        local id = tonumber(emoteInputValue and emoteInputValue:gsub("%D", ""))
        if not id then notify("Emote", "Ungueltige ID") return end
        local hum = getHum()
        if not hum then return end
        local animator = hum:FindFirstChildOfClass("Animator")
        if not animator then return end
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://" .. id
        local track = animator:LoadAnimation(anim)
        track.Priority = Enum.AnimationPriority.Action
        track.Looped = true
        track:Play()
        notify("Emote", "Emote laeuft")
    end,
})

Tabs.Player:Button({
    Title = "Alle Animationen stoppen",
    Callback = function()
        local hum = getHum()
        if hum then
            for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
                track:Stop()
            end
            notify("Animationen", "Alle Animationen gestoppt")
        end
    end,
})

Tabs.Player:Toggle({
    Title = "Infinite Jump",
    Value = false,
    Callback = function(state)
        Hub.Toggles.InfJump = state
        if state then
            Hub.Connections.InfJump = UserInputService.JumpRequest:Connect(function()
                if Hub.Toggles.InfJump then
                    local hum = getHum()
                    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                end
            end)
        else
            if Hub.Connections.InfJump then
                Hub.Connections.InfJump:Disconnect()
                Hub.Connections.InfJump = nil
            end
        end
    end,
})

Tabs.Player:Toggle({
    Title = "Noclip",
    Value = false,
    Callback = function(state)
        Hub.Toggles.Noclip = state
        if state then
            Hub.Connections.Noclip = RunService.Stepped:Connect(function()
                local char = getChar()
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        else
            if Hub.Connections.Noclip then
                Hub.Connections.Noclip:Disconnect()
                Hub.Connections.Noclip = nil
            end
        end
    end,
})

Tabs.Player:Section({ Title = "Player Utilities" })

Tabs.Player:Toggle({
    Title = "Anti-Seat",
    Value = false,
    Callback = function(state)
        Hub.Toggles.AntiSeat = state
        local hum = getHum()
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.Seated, not state)
        end
    end,
})

Tabs.Player:Toggle({
    Title = "Click TP",
    Desc = "Strg gedrueckt halten und klicken",
    Value = false,
    Callback = function(state)
        Hub.Toggles.ClickTP = state
        if state then
            Hub.Connections.ClickTP = UserInputService.InputBegan:Connect(function(input, gpe)
                if gpe then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                    local mouse = LocalPlayer:GetMouse()
                    if mouse.Hit then
                        teleportTo(mouse.Hit.Position + Vector3.new(0, 3, 0))
                    end
                end
            end)
        else
            if Hub.Connections.ClickTP then
                Hub.Connections.ClickTP:Disconnect()
                Hub.Connections.ClickTP = nil
            end
        end
    end,
})

Tabs.Player:Toggle({
    Title = "Freecam",
    Desc = "Kamera frei durch die Map bewegen",
    Value = false,
    Callback = function(state)
        Hub.Toggles.FreeCam = state
        local hrp = getHRP()
        if state and hrp then
            hrp.Anchored = true
            Camera.CameraType = Enum.CameraType.Scriptable
            Hub.Connections.FreeCam = RunService.RenderStepped:Connect(function()
                if not Hub.Toggles.FreeCam then return end
                local camCFrame = Camera.CFrame
                local move = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += camCFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= camCFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += camCFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= camCFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.new(0, 1, 0) end
                Camera.CFrame = camCFrame + (move * 1.5)
            end)
        else
            if Hub.Connections.FreeCam then
                Hub.Connections.FreeCam:Disconnect()
                Hub.Connections.FreeCam = nil
            end
            local hrpNow = getHRP()
            if hrpNow then hrpNow.Anchored = false end
            Camera.CameraType = Enum.CameraType.Custom
        end
    end,
})

Tabs.Player:Section({ Title = "RP Name & Bio" })

local rpNameInput = ""
Tabs.Player:Input({
    Title = "RP Name setzen",
    Placeholder = "Neuer RP Name",
    Value = "",
    Callback = function(val)
        rpNameInput = val
    end,
})

Tabs.Player:Button({
    Title = "RP Name anwenden",
    Callback = function()
        if rpNameInput == "" then notify("RP Name", "Erst Namen eingeben") return end
        if fireRemote("RPNameText", rpNameInput) then
            notify("RP Name", "Name gesetzt: " .. rpNameInput)
        else
            notify("RP Name", "Remote nicht gefunden")
        end
    end,
})

Tabs.Player:Button({
    Title = "Empty Name",
    Callback = function()
        fireRemote("RPNameText", " ")
        notify("RP Name", "Name geleert")
    end,
})

Tabs.Player:Button({
    Title = "Empty Bio",
    Callback = function()
        fireRemote("RPNameText", "​")
        notify("RP Bio", "Bio geleert")
    end,
})

Tabs.Player:Toggle({
    Title = "Rainbow RP Name",
    Value = false,
    Callback = function(state)
        Hub.Toggles.RainbowName = state
        if state then
            task.spawn(function()
                while Hub.Toggles.RainbowName do
                    local ren = RemoteResolver:get("RPNameColor")
                    if ren then
                        pcall(function() ren:FireServer(Color3.fromHSV(tick() % 5 / 5, 1, 1)) end)
                    end
                    task.wait(0.5)
                end
            end)
        end
    end,
})

Tabs.Protection:Section({ Title = "Schutz-Features" })

Tabs.Protection:Toggle({
    Title = "Anti-Void",
    Value = false,
    Callback = function(state)
        Hub.Toggles.AntiVoid = state
        if state then
            Hub.Connections.AntiVoid = RunService.Heartbeat:Connect(function()
                local hrp = getHRP()
                if hrp and hrp.Position.Y < -50 then
                    teleportTo(Vector3.new(hrp.Position.X, 10, hrp.Position.Z))
                end
            end)
        else
            if Hub.Connections.AntiVoid then
                Hub.Connections.AntiVoid:Disconnect()
                Hub.Connections.AntiVoid = nil
            end
        end
    end,
})

Tabs.Protection:Toggle({
    Title = "Anti-Fling",
    Value = false,
    Callback = function(state)
        Hub.Toggles.AntiFling = state
        if state then
            Hub.Connections.AntiFling = RunService.Heartbeat:Connect(function()
                local hrp = getHRP()
                if hrp and hrp.AssemblyAngularVelocity.Magnitude > 100 then
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        else
            if Hub.Connections.AntiFling then
                Hub.Connections.AntiFling:Disconnect()
                Hub.Connections.AntiFling = nil
            end
        end
    end,
})

Tabs.Protection:Toggle({
    Title = "Anti-Sit",
    Value = false,
    Callback = function(state)
        Hub.Toggles.ProtectionSit = state
        if state then
            Hub.Connections.ProtectionSit = RunService.Heartbeat:Connect(function()
                local hum = getHum()
                if hum and hum.Sit then hum.Sit = false end
            end)
        else
            if Hub.Connections.ProtectionSit then
                Hub.Connections.ProtectionSit:Disconnect()
                Hub.Connections.ProtectionSit = nil
            end
        end
    end,
})

Tabs.Protection:Toggle({
    Title = "Anti-AFK",
    Value = true,
    Callback = function(state)
        Hub.Toggles.AntiAFK = state
    end,
})

Tabs.Teleports:Section({ Title = "Quick Teleports" })

Tabs.Teleports:Button({
    Title = "Zum Spawn teleportieren",
    Callback = function()
        teleportTo(Vector3.new(0, 10, 0))
        notify("Teleport", "Willkommen am Spawn")
    end,
})

Tabs.Teleports:Section({ Title = "Secret Locations" })

local secretNames = {}
for name in pairs(SECRET_WAYPOINTS) do table.insert(secretNames, name) end
table.sort(secretNames)

local selectedSecret = secretNames[1]
Tabs.Teleports:Dropdown({
    Title = "Secret auswaehlen",
    Values = secretNames,
    Value = selectedSecret,
    Callback = function(val)
        selectedSecret = val
    end,
})

Tabs.Teleports:Button({
    Title = "Zu Secret teleportieren",
    Callback = function()
        local pos = SECRET_WAYPOINTS[selectedSecret]
        if pos then
            teleportTo(pos)
            notify("Teleport", "Zu " .. tostring(selectedSecret))
        end
    end,
})

Tabs.Teleports:Section({ Title = "Town Locations" })

local townNames = {}
for name in pairs(TOWN_WAYPOINTS) do table.insert(townNames, name) end
table.sort(townNames)

local selectedTown = townNames[1]
Tabs.Teleports:Dropdown({
    Title = "Ort auswaehlen",
    Values = townNames,
    Value = selectedTown,
    Callback = function(val)
        selectedTown = val
    end,
})

Tabs.Teleports:Button({
    Title = "Zum Ort teleportieren",
    Callback = function()
        local pos = TOWN_WAYPOINTS[selectedTown]
        if pos then
            teleportTo(pos)
            notify("Teleport", "Zu " .. tostring(selectedTown))
        end
    end,
})

Tabs.Items:Section({ Title = "Fast Item Duplicator" })

Tabs.Items:Slider({
    Title = "Dupe Amount",
    Step = 1,
    Value = { Min = 1, Max = 100, Default = 25 },
    Callback = function(val)
        Hub.DupeAmount = val
    end,
})

local dupeItemsList = {
    "Equipped Tool", "ChainSaw", "MoneyGun", "Cannon", "NuclearBarrel",
    "Crystals", "SnowballCannon", "SuperCannon", "DuffleBagMoney",
}

Tabs.Items:Dropdown({
    Title = "Item zum Duplizieren",
    Values = dupeItemsList,
    Value = Hub.SelectedDupeItem,
    Callback = function(val)
        Hub.SelectedDupeItem = val
    end,
})

Tabs.Items:Button({
    Title = "Selected Item duplizieren",
    Callback = function()
        local targetName = Hub.SelectedDupeItem
        if targetName == "Equipped Tool" then
            local char = getChar()
            local held = char and char:FindFirstChildOfClass("Tool")
            if held then
                targetName = held.Name
            else
                local bp = LocalPlayer:FindFirstChild("Backpack")
                local first = bp and bp:FindFirstChildOfClass("Tool")
                if first then
                    targetName = first.Name
                else
                    notify("Dupe", "Item halten oder aus der Liste waehlen")
                    return
                end
            end
        end
        for _ = 1, Hub.DupeAmount do
            task.spawn(function()
                invokeRemote("Tool", "PickingTools", targetName)
            end)
        end
        notify("Dupe", string.format("%d Kopien von %s erstellt", Hub.DupeAmount, targetName))
    end,
})

Tabs.Items:Button({
    Title = "Alle Backpack-Items duplizieren",
    Callback = function()
        local bp = LocalPlayer:FindFirstChild("Backpack")
        local char = getChar()
        local found = {}
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") and not table.find(found, t.Name) then
                    table.insert(found, t.Name)
                end
            end
        end
        if char then
            for _, t in ipairs(char:GetChildren()) do
                if t:IsA("Tool") and not table.find(found, t.Name) then
                    table.insert(found, t.Name)
                end
            end
        end
        if #found == 0 then
            notify("Dupe", "Keine Tools im Backpack")
            return
        end
        for _, name in ipairs(found) do
            for _ = 1, math.min(Hub.DupeAmount, 25) do
                task.spawn(function()
                    invokeRemote("Tool", "PickingTools", name)
                end)
            end
        end
        notify("Dupe", string.format("%d Item-Typen dupliziert", #found))
    end,
})

Tabs.Items:Button({
    Title = "Alle Items holen",
    Callback = function()
        local count = 0
        for _, toolName in ipairs(ALL_GAME_TOOLS) do
            task.spawn(function()
                local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
                local ch = LocalPlayer.Character
                if not ((bp and bp:FindFirstChild(toolName)) or (ch and ch:FindFirstChild(toolName))) then
                    invokeRemote("Tool", "PickingTools", toolName)
                end
            end)
            count += 1
        end
        notify("Items", string.format("%d Items werden geholt", count))
    end,
})

Tabs.Items:Section({ Title = "Secret Items" })

local SECRET_TOOLS_LIST = {
    ["ChainSaw"] = "ChainSaw",
    ["Money Gun"] = "MoneyGun",
    ["Cannon"] = "Cannon",
    ["Nuclear Barrel"] = "NuclearBarrel",
    ["Snow Cannon"] = "SnowballCannon",
    ["Crystals"] = "Crystals",
    ["Super Cannon"] = "SuperCannon",
    ["Money Bag"] = "DuffleBagMoney",
}

for title, name in pairs(SECRET_TOOLS_LIST) do
    Tabs.Items:Button({
        Title = "Get " .. title,
        Callback = function()
            equipToolByName(name)
            notify("Items", title .. " geholt")
        end,
    })
end

Tabs.Items:Section({ Title = "Inventory Controls" })

Tabs.Items:Button({
    Title = "Alle Tools equippen",
    Callback = function()
        local hum = getHum()
        if hum and LocalPlayer.Backpack then
            for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if t:IsA("Tool") then hum:EquipTool(t) end
            end
        end
        notify("Items", "Alle Tools equipped")
    end,
})

Tabs.Items:Button({
    Title = "Alle Items droppen",
    Callback = function()
        local hrp = getHRP()
        if not hrp or not LocalPlayer.Backpack then return end
        local n = 0
        for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if t:IsA("Tool") then
                t.Parent = Workspace
                if t:FindFirstChild("Handle") then
                    t.Handle.CFrame = hrp.CFrame * CFrame.new(math.random(-4, 4), 2, math.random(-4, 4))
                end
                n += 1
            end
        end
        notify("Items", n .. " Tools gedroppt")
    end,
})

Tabs.Items:Button({
    Title = "Inventar leeren",
    Callback = function()
        fireRemote("ClearTools")
        if LocalPlayer.Backpack then
            for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if t:IsA("Tool") then t:Destroy() end
            end
        end
        notify("Items", "Inventar geleert")
    end,
})

Tabs.Items:Section({ Title = "Prop Trails" })

Tabs.Items:Toggle({
    Title = "Prop Trail starten",
    Value = false,
    Callback = function(state)
        Hub.Toggles.Trails = state
        if state then
            task.spawn(function()
                while Hub.Toggles.Trails do
                    local hrp = getHRP()
                    if hrp then
                        local p = Instance.new("Part")
                        p.Size = Vector3.new(2, 2, 2)
                        p.Position = hrp.Position - (hrp.CFrame.LookVector * 4)
                        p.Anchored = true
                        p.CanCollide = false
                        p.Material = Enum.Material.Neon
                        p.Color = Color3.fromHSV(tick() % 4 / 4, 1, 1)
                        p.Parent = Workspace
                        game:GetService("Debris"):AddItem(p, 3)
                    end
                    task.wait(0.12)
                end
            end)
        end
    end,
})

local function getLocalCar()
    local hum = getHum()
    local seat = hum and hum.SeatPart
    if seat and seat:IsA("VehicleSeat") then
        local car = seat:FindFirstAncestorOfClass("Model")
        return car or seat.Parent, seat
    end
    local vf = Workspace:FindFirstChild("Vehicles")
    if vf and hum then
        for _, car in ipairs(vf:GetChildren()) do
            local s = car:FindFirstChildWhichIsA("VehicleSeat", true)
            if s and s.Occupant == hum then
                return car, s
            end
        end
    end
    return nil, nil
end

local function getAllVehicles()
    local res = {}
    local vf = Workspace:FindFirstChild("Vehicles")
    if vf then
        for _, v in ipairs(vf:GetChildren()) do
            if v:IsA("Model") then table.insert(res, v) end
        end
    end
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and (v:FindFirstChildWhichIsA("VehicleSeat") or v.Name:lower():find("car")) then
            if not table.find(res, v) then table.insert(res, v) end
        end
    end
    return res
end

Tabs.Vehicles:Section({ Title = "Car Speed & Handling" })

Tabs.Vehicles:Slider({
    Title = "Car Speed",
    Value = { Min = 10, Max = 300, Default = 45 },
    Callback = function(val)
        local _, seat = getLocalCar()
        if seat then seat.MaxSpeed = val end
    end,
})

Tabs.Vehicles:Toggle({
    Title = "Auto Unflip",
    Value = false,
    Callback = function(state)
        Hub.Toggles.AutoRight = state
        if state then
            Hub.Connections.AutoRight = RunService.Heartbeat:Connect(function()
                local car, seat = getLocalCar()
                local root = car and (car.PrimaryPart or seat)
                if root and root.CFrame.UpVector.Y < 0.2 then
                    root.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0)) * CFrame.Angles(0, math.rad(root.Orientation.Y), 0)
                    root.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        else
            if Hub.Connections.AutoRight then
                Hub.Connections.AutoRight:Disconnect()
                Hub.Connections.AutoRight = nil
            end
        end
    end,
})

Tabs.Vehicles:Toggle({
    Title = "Car Fly",
    Value = false,
    Callback = function(state)
        Hub.Toggles.CarFly = state
        local car, seat = getLocalCar()
        local root = car and (car.PrimaryPart or seat)
        if not root then return end
        if state then
            local bv, bg = Instance.new("BodyVelocity"), Instance.new("BodyGyro")
            bv.Name, bg.Name = "Hub_CarFlyBV", "Hub_CarFlyBG"
            bv.MaxForce = Vector3.new(9e5, 9e5, 9e5)
            bg.MaxTorque = Vector3.new(9e5, 9e5, 9e5)
            bv.Velocity = Vector3.zero
            bg.CFrame = root.CFrame
            bv.Parent = root
            bg.Parent = root
            Hub.Connections.CarFly = RunService.RenderStepped:Connect(function()
                if not Hub.Toggles.CarFly or not root.Parent then return end
                bg.CFrame = Camera.CFrame
                local dir = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end
                bv.Velocity = dir * 75
            end)
            Hub._CarFlyParts = { bv, bg }
        else
            if Hub.Connections.CarFly then
                Hub.Connections.CarFly:Disconnect()
                Hub.Connections.CarFly = nil
            end
            if Hub._CarFlyParts then
                for _, inst in ipairs(Hub._CarFlyParts) do
                    if inst and inst.Parent then inst:Destroy() end
                end
                Hub._CarFlyParts = nil
            end
        end
    end,
})

Tabs.Vehicles:Section({ Title = "Car Extras" })

Tabs.Vehicles:Button({ Title = "Hazard Lights", Callback = function() fireRemote("Car", "HazardLights") end })
Tabs.Vehicles:Button({ Title = "Headlights", Callback = function() fireRemote("Car", "Headlights") end })

Tabs.Vehicles:Toggle({
    Title = "Rainbow Car Color",
    Value = false,
    Callback = function(state)
        Hub.Toggles.ChromaCar = state
        if state then
            task.spawn(function()
                local hue = 0
                while Hub.Toggles.ChromaCar do
                    hue = (hue + 0.03) % 1
                    fireRemote("Car", "CarColor", Color3.fromHSV(hue, 1, 1))
                    task.wait(0.2)
                end
            end)
        end
    end,
})

Tabs.Vehicles:Section({ Title = "World Vehicle Controls" })

Tabs.Vehicles:Button({
    Title = "Alle Autos zu mir",
    Callback = function()
        local hrp = getHRP()
        if not hrp then return end
        for _, model in ipairs(getAllVehicles()) do
            pcall(function()
                model:PivotTo(hrp.CFrame * CFrame.new(math.random(-15, 15), 3, math.random(-15, 15)))
            end)
        end
        notify("Vehicles", "Alle Autos teleportiert")
    end,
})

Tabs.Vehicles:Button({
    Title = "Zum ersten Fahrzeug teleportieren",
    Callback = function()
        local hrp = getHRP()
        if not hrp then return end
        local best, bestDist = nil, math.huge
        for _, model in ipairs(getAllVehicles()) do
            local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
            if root then
                local d = (root.Position - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = root
                end
            end
        end
        if best then
            teleportTo(best.CFrame * CFrame.new(0, 5, 0))
        else
            notify("Vehicles", "Kein Fahrzeug gefunden")
        end
    end,
})

Tabs.Vehicles:Button({
    Title = "Alle Autos flingen",
    Callback = function()
        for _, model in ipairs(getAllVehicles()) do
            local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
            if root and not root.Anchored then
                root.AssemblyLinearVelocity = Vector3.new(math.random(-300, 300), 400, math.random(-300, 300))
                root.AssemblyAngularVelocity = Vector3.new(300, 300, 300)
            end
        end
        notify("Vehicles", "Alle Autos geflingt")
    end,
})

local function skidFling(player)
    if player == LocalPlayer then return false end
    local myHRP = getHRP()
    if not myHRP or not myHRP.Parent then return false end
    local tRoot = getHRP(player)
    local tHum = getHum(player)
    if not tRoot or not tRoot.Parent then return false end
    if tHum and tHum.Health <= 0 then return false end

    local startPos = myHRP.CFrame
    local myHumNow = getHum()
    local savedWS = myHumNow and myHumNow.WalkSpeed
    local savedJP = myHumNow and myHumNow.JumpPower

    local bv = Instance.new("BodyAngularVelocity")
    bv.AngularVelocity = Vector3.new(0, 1e5, 0)
    bv.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bv.P = 20e3
    bv.Parent = myHRP

    for _ = 1, 45 do
        local tr = getHRP(player)
        if not tr or not tr.Parent then break end
        myHRP.CFrame = CFrame.new(tr.Position) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
        myHRP.AssemblyLinearVelocity = Vector3.new(math.random(-40, 40), math.random(30, 80), math.random(-40, 40))
        task.wait()
    end

    bv:Destroy()
    myHRP.AssemblyLinearVelocity = Vector3.zero
    myHRP.AssemblyAngularVelocity = Vector3.zero
    myHRP.CFrame = startPos

    local myHum = getHum()
    if myHum then
        if savedWS then myHum.WalkSpeed = savedWS end
        if savedJP then myHum.JumpPower = savedJP end
        myHum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
    return true
end

Tabs.Target:Section({ Title = "Zielspieler waehlen" })

local PlayerDropdown = Tabs.Target:Dropdown({
    Title = "Spielerliste",
    Values = getPlayerList(),
    Value = "None",
    Callback = function(selected)
        Hub.TargetPlayer = getPlayerByName(selected)
    end,
})

local function refreshPlayerListDropdown()
    pcall(function()
        if PlayerDropdown and PlayerDropdown.Refresh then
            PlayerDropdown:Refresh(getPlayerList(), (Hub.TargetPlayer and Hub.TargetPlayer.Name) or "None")
        end
    end)
end

Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    refreshPlayerListDropdown()
end)

Players.PlayerRemoving:Connect(function(p)
    if Hub.TargetPlayer == p then Hub.TargetPlayer = nil end
    task.wait(0.5)
    refreshPlayerListDropdown()
end)

Tabs.Target:Button({
    Title = "Spielerliste aktualisieren",
    Callback = function()
        refreshPlayerListDropdown()
        notify("Players", "Spielerliste aktualisiert")
    end,
})

Tabs.Target:Button({
    Title = "Goto Player",
    Callback = function()
        if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
        local tHRP = getHRP(Hub.TargetPlayer)
        if tHRP then
            teleportTo(tHRP.CFrame * CFrame.new(0, 0, 3))
        end
    end,
})

Tabs.Target:Toggle({
    Title = "Follow Player",
    Value = false,
    Callback = function(state)
        Hub.Toggles.Follow = state
        if state then
            Hub.Connections.Follow = RunService.Heartbeat:Connect(function()
                if not Hub.Toggles.Follow or not Hub.TargetPlayer then return end
                local tHRP = getHRP(Hub.TargetPlayer)
                local myHRP = getHRP()
                if tHRP and myHRP then
                    if (myHRP.Position - tHRP.Position).Magnitude > 5 then
                        myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 3)
                    end
                end
            end)
        else
            if Hub.Connections.Follow then
                Hub.Connections.Follow:Disconnect()
                Hub.Connections.Follow = nil
            end
        end
    end,
})

Tabs.Target:Toggle({
    Title = "Fling Aura",
    Value = false,
    Callback = function(state)
        Hub.Toggles.FlingAura = state
        if state then
            task.spawn(function()
                while Hub.Toggles.FlingAura do
                    local myHRP = getHRP()
                    if myHRP then
                        for _, p in ipairs(Players:GetPlayers()) do
                            if p ~= LocalPlayer then
                                local tRoot = getHRP(p)
                                local tHum = getHum(p)
                                if tRoot and tHum and tHum.Health > 0 then
                                    if (myHRP.Position - tRoot.Position).Magnitude <= 14 then
                                        task.spawn(skidFling, p)
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.6)
                end
            end)
        end
    end,
})

Tabs.Target:Button({
    Title = "Kill Target",
    Callback = function()
        if not Hub.TargetPlayer then notify("Kill", "Erst Ziel waehlen") return end
        task.spawn(function()
            if skidFling(Hub.TargetPlayer) then
                notify("Kill", "Kill ausgefuehrt")
            else
                notify("Kill", "Ziel nicht erreichbar")
            end
        end)
    end,
})

local flingActive = false
Tabs.Target:Button({
    Title = "Kill All",
    Callback = function()
        if flingActive then return end
        flingActive = true
        notify("Kill", "Kill All gestartet")
        task.spawn(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    pcall(skidFling, p)
                    task.wait(0.3)
                end
            end
            flingActive = false
            notify("Kill", "Kill All fertig")
        end)
    end,
})

local autoKillActive = false
Tabs.Target:Toggle({
    Title = "Auto Kill Target",
    Value = false,
    Callback = function(state)
        autoKillActive = state
        if state then
            task.spawn(function()
                while autoKillActive do
                    if Hub.TargetPlayer then
                        local tRoot = getHRP(Hub.TargetPlayer)
                        local myHRP = getHRP()
                        local tHum = getHum(Hub.TargetPlayer)
                        if tRoot and myHRP and tHum and tHum.Health > 0 then
                            if (myHRP.Position - tRoot.Position).Magnitude <= 12 then
                                skidFling(Hub.TargetPlayer)
                            else
                                teleportTo(tRoot.CFrame * CFrame.new(0, 0, 2))
                            end
                        end
                    end
                    task.wait(1)
                end
            end)
        end
    end,
})

Tabs.Target:Section({ Title = "Orbit Player" })

Tabs.Target:Slider({
    Title = "Orbit Radius",
    Step = 1,
    Value = { Min = 3, Max = 30, Default = 6 },
    Callback = function(val) Hub.OrbitRadius = val end,
})

Tabs.Target:Slider({
    Title = "Orbit Speed",
    Step = 1,
    Value = { Min = 1, Max = 15, Default = 4 },
    Callback = function(val) Hub.OrbitSpeed = val end,
})

Tabs.Target:Toggle({
    Title = "Orbit Target",
    Value = false,
    Callback = function(state)
        Hub.Toggles.Orbit = state
        if state then
            if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
            Hub.Connections.Orbit = RunService.RenderStepped:Connect(function(dt)
                if not Hub.Toggles.Orbit or not Hub.TargetPlayer then return end
                local tHRP = getHRP(Hub.TargetPlayer)
                local myHRP = getHRP()
                if tHRP and myHRP then
                    Hub.OrbitAngle = (Hub.OrbitAngle + dt * Hub.OrbitSpeed) % (math.pi * 2)
                    local offset = Vector3.new(math.cos(Hub.OrbitAngle) * Hub.OrbitRadius, 1, math.sin(Hub.OrbitAngle) * Hub.OrbitRadius)
                    myHRP.CFrame = CFrame.new(tHRP.Position + offset, tHRP.Position)
                end
            end)
        else
            if Hub.Connections.Orbit then
                Hub.Connections.Orbit:Disconnect()
                Hub.Connections.Orbit = nil
            end
        end
    end,
})

Tabs.Target:Button({
    Title = "Fling Target Player",
    Callback = function()
        if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
        task.spawn(function() skidFling(Hub.TargetPlayer) end)
    end,
})

Tabs.Target:Button({
    Title = "Kill By Car",
    Callback = function()
        if not Hub.TargetPlayer then notify("Troll", "Erst Ziel waehlen") return end
        local tHRP = getHRP(Hub.TargetPlayer)
        local car, seat = getLocalCar()
        local root = car and (car.PrimaryPart or seat)
        if root and tHRP then
            root.CFrame = tHRP.CFrame * CFrame.new(0, 1, -2)
            root.AssemblyLinearVelocity = tHRP.CFrame.LookVector * 150
        else
            notify("Troll", "Erst in ein Auto setzen")
        end
    end,
})

Tabs.Trolls:Section({ Title = "Prop Kill / Bring / Fling" })

local TrollProp = "Couch"
Tabs.Trolls:Dropdown({
    Title = "Troll-Prop",
    Values = TROLL_PROPS,
    Value = "Couch",
    Callback = function(v) TrollProp = v end,
})

local function propTroll(mode)
    if not Hub.TargetPlayer then notify("Troll", "Erst Ziel im Target-Tab waehlen") return end
    local tHRP = getHRP(Hub.TargetPlayer)
    local myHRP = getHRP()
    if not tHRP then notify("Troll", "Ziel nicht erreichbar") return end
    if not RemoteResolver:get("Props") then notify("Troll", "Props-Remote fehlt") return end

    if mode == "void" then
        spawnProp(TrollProp, tHRP.CFrame * CFrame.new(0, -1, 0))
        task.wait(0.4)
        spawnProp(TrollProp, CFrame.new(0, -450, 0))
        notify("Troll", "Ziel ins Void geschickt")
    elseif mode == "flingsky" then
        spawnProp(TrollProp, tHRP.CFrame * CFrame.new(0, -1, 0))
        task.wait(0.4)
        spawnProp(TrollProp, CFrame.new(tHRP.Position + Vector3.new(0, 500, 0)))
        notify("Troll", "Ziel in den Himmel geflingt")
    elseif mode == "bring" then
        if not myHRP then return end
        spawnProp(TrollProp, tHRP.CFrame * CFrame.new(0, -1, 0))
        task.wait(0.4)
        spawnProp(TrollProp, myHRP.CFrame * CFrame.new(0, 0, -4))
        notify("Troll", "Ziel gebracht")
    elseif mode == "bury" then
        spawnProp(TrollProp, tHRP.CFrame, 10)
        task.wait(0.2)
        for i = 1, 12 do
            spawnProp(TrollProp, CFrame.new(tHRP.Position + Vector3.new(math.random(-3, 3), i * 2, math.random(-3, 3))))
        end
        notify("Troll", "Ziel lebendig begraben")
    elseif mode == "cage" then
        for angle = 0, 350, 30 do
            local rad = math.rad(angle)
            local offset = Vector3.new(math.cos(rad) * 5, 0, math.sin(rad) * 5)
            spawnProp(TrollProp, CFrame.new(tHRP.Position + offset) * CFrame.Angles(0, rad, 0))
        end
        task.wait(0.2)
        for i = 1, 4 do
            spawnProp(TrollProp, CFrame.new(tHRP.Position + Vector3.new(0, i * 4, 0)))
        end
        notify("Troll", "Ziel eingesperrt")
    elseif mode == "tower" then
        for i = 1, 15 do
            spawnProp(TrollProp, CFrame.new(tHRP.Position + Vector3.new(0, -2 + (i * 3), 0)))
        end
        notify("Troll", "Ziel in Turm eingemauert")
    end
end

Tabs.Trolls:Button({ Title = "Bring Target (Prop)", Callback = function() propTroll("bring") end })
Tabs.Trolls:Button({ Title = "Kill Target (Void Prop)", Callback = function() propTroll("void") end })
Tabs.Trolls:Button({ Title = "Fling Target in den Himmel", Callback = function() propTroll("flingsky") end })
Tabs.Trolls:Button({ Title = "Target lebendig begraben", Callback = function() propTroll("bury") end })
Tabs.Trolls:Button({ Title = "Target eingesperrt (Kaefig)", Callback = function() propTroll("cage") end })
Tabs.Trolls:Button({ Title = "Target in Turm einmauern", Callback = function() propTroll("tower") end })

Tabs.Trolls:Section({ Title = "Prop Massen-Trolls" })

Tabs.Trolls:Button({
    Title = "Prop Regen auf Target",
    Callback = function()
        if not Hub.TargetPlayer then notify("Troll", "Erst Ziel waehlen") return end
        task.spawn(function()
            for _ = 1, 25 do
                local tHRP = getHRP(Hub.TargetPlayer)
                if tHRP then
                    spawnProp(TROLL_PROPS[math.random(#TROLL_PROPS)], CFrame.new(tHRP.Position + Vector3.new(math.random(-8, 8), 80 + math.random(20), math.random(-8, 8))))
                end
                task.wait(0.05)
            end
            notify("Troll", "Prop-Regen gestartet")
        end)
    end,
})

Tabs.Trolls:Button({
    Title = "Prop Regen auf ALLE",
    Callback = function()
        task.spawn(function()
            for _ = 1, 3 do
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        local tHRP = getHRP(p)
                        if tHRP then
                            spawnProp(TROLL_PROPS[math.random(#TROLL_PROPS)], CFrame.new(tHRP.Position + Vector3.new(math.random(-6, 6), 80, math.random(-6, 6))))
                        end
                    end
                end
                task.wait(0.4)
            end
            notify("Troll", "Prop-Regen auf alle gesendet")
        end)
    end,
})

local autoPropRain = false
Tabs.Trolls:Toggle({
    Title = "Auto Prop-Regen (Target)",
    Value = false,
    Callback = function(state)
        autoPropRain = state
        if state then
            task.spawn(function()
                while autoPropRain do
                    if Hub.TargetPlayer then
                        local tHRP = getHRP(Hub.TargetPlayer)
                        if tHRP then
                            spawnProp(TROLL_PROPS[math.random(#TROLL_PROPS)], CFrame.new(tHRP.Position + Vector3.new(math.random(-5, 5), 50, math.random(-5, 5))))
                        end
                    end
                    if not autoPropRain then break end
                    task.wait(0.15)
                end
            end)
        end
    end,
})

Tabs.Trolls:Button({
    Title = "Alle Spieler lebendig begraben",
    Callback = function()
        task.spawn(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    local tHRP = getHRP(p)
                    if tHRP then
                        task.spawn(function()
                            spawnProp(TROLL_PROPS[math.random(#TROLL_PROPS)], tHRP.CFrame, 5)
                            for i = 1, 8 do
                                spawnProp(TROLL_PROPS[math.random(#TROLL_PROPS)], CFrame.new(tHRP.Position + Vector3.new(math.random(-3, 3), i * 2, math.random(-3, 3))))
                            end
                        end)
                    end
                end
                task.wait(0.1)
            end
            notify("Troll", "Alle begraben")
        end)
    end,
})

Tabs.Trolls:Button({
    Title = "Alle Spieler einfrieren",
    Callback = function()
        task.spawn(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    local tHRP = getHRP(p)
                    if tHRP then
                        spawnProp(TROLL_PROPS[math.random(#TROLL_PROPS)], tHRP.CFrame, 4)
                    end
                end
            end
            notify("Troll", "Alle eingefroren")
        end)
    end,
})

Tabs.Trolls:Section({ Title = "Spinner & Whirlpool" })

Tabs.Trolls:Toggle({
    Title = "Target Prop-Spinner",
    Desc = "Props kreisen um das Ziel",
    Value = false,
    Callback = function(state)
        Hub.Toggles.PropSpinner = state
        if state then
            task.spawn(function()
                local angle = 0
                while Hub.Toggles.PropSpinner do
                    if Hub.TargetPlayer then
                        local tHRP = getHRP(Hub.TargetPlayer)
                        if tHRP then
                            angle = (angle + 0.6) % (math.pi * 2)
                            for i = 1, 4 do
                                local a = angle + (i * math.pi / 2)
                                local offset = Vector3.new(math.cos(a) * 6, 1, math.sin(a) * 6)
                                spawnProp(TROLL_PROPS[math.random(#TROLL_PROPS)], CFrame.new(tHRP.Position + offset))
                            end
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    end,
})

Tabs.Trolls:Toggle({
    Title = "Whirlpool (Props um MICH)",
    Value = false,
    Callback = function(state)
        Hub.Toggles.Whirl = state
        if state then
            task.spawn(function()
                local angle = 0
                while Hub.Toggles.Whirl do
                    local hrp = getHRP()
                    if hrp then
                        angle = (angle + 0.4) % (math.pi * 2)
                        for i = 1, 5 do
                            local a = angle + (i * math.pi / 5)
                            local offset = Vector3.new(math.cos(a) * 7, 1.5, math.sin(a) * 7)
                            spawnProp(TROLL_PROPS[math.random(#TROLL_PROPS)], CFrame.new(hrp.Position + offset) * CFrame.Angles(0, -a, 0))
                        end
                    end
                    if not Hub.Toggles.Whirl then break end
                    task.wait(0.35)
                end
            end)
        end
    end,
})

Tabs.Trolls:Section({ Title = "Chat Spam" })

local chatSpamText = "Brookhaven Hub by CoolStudios"
Tabs.Trolls:Input({
    Title = "Spam Nachricht",
    Placeholder = "Nachricht eingeben...",
    Value = "",
    Callback = function(val)
        if val and val ~= "" then chatSpamText = val end
    end,
})

Tabs.Trolls:Toggle({
    Title = "Chat Spam",
    Value = false,
    Callback = function(state)
        Hub.Toggles.ChatSpam = state
        if state then
            task.spawn(function()
                while Hub.Toggles.ChatSpam do
                    pcall(function()
                        local chatRemote = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents", true)
                        if chatRemote then
                            local sayMsg = chatRemote and (chatRemote:FindFirstChild("SayMessageRequest") or chatRemote)
                            if sayMsg and sayMsg:IsA("RemoteEvent") then
                                sayMsg:FireServer(chatSpamText, "All")
                            end
                        end
                    end)
                    task.wait(1.5)
                end
            end)
        end
    end,
})

Tabs.Trolls:Button({
    Title = "Fake-Ban Troll (Haus)",
    Desc = "Bannt alle kurz aus deinem Haus und entbannt wieder",
    Callback = function()
        local ph = RemoteResolver:get("PlayersHouse")
        if ph then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then pcall(function() ph:FireServer("BanPlayerFromHouse", p) end) end
            end
            notify("Troll", "Alle gebannt")
            task.wait(3)
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then pcall(function() ph:FireServer("UnBanPlayerFromHouse", p) end) end
            end
            notify("Troll", "Alle wieder entbannt")
        else
            notify("Troll", "House-Remote fehlt")
        end
    end,
})

Tabs.Family:Section({ Title = "Family Controls" })

Tabs.Family:Button({
    Title = "Alle zur Familie einladen",
    Callback = function()
        local pt = RemoteResolver:get("PlayerTrigger")
        if not pt then notify("Family", "Remote fehlt") return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                pcall(function() pt:FireServer("FamilyInvite", p) end)
            end
        end
        notify("Family", "Alle eingeladen")
    end,
})

Tabs.Family:Section({ Title = "Baby Controls" })

Tabs.Family:Button({
    Title = "Baby Boy spawnen",
    Callback = function()
        local bf = RemoteResolver:get("BabyFollow")
        if not bf then notify("Baby", "Remote fehlt") return end
        pcall(function() bf:FireServer("SpawnChild", "Boy") end)
        notify("Baby", "Baby gespawnt")
    end,
})

Tabs.Family:Button({
    Title = "Baby loeschen",
    Callback = function()
        local bf = RemoteResolver:get("BabyFollow")
        if bf then
            pcall(function() bf:FireServer("DeleteFollowCharacter") end)
            notify("Baby", "Geloescht")
        end
    end,
})

local function getHouseLotsFolder()
    return Workspace:FindFirstChild("001_Lots") or Workspace:FindFirstChild("Lots")
end

local function removeBanWallsInLot(lot)
    local removed = 0
    for _, obj in ipairs(lot:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n:find("bannedplayers") or n:find("ban") or (n:find("barrier") and obj.Transparency < 0.6) then
                obj.CanCollide = false
                obj.Transparency = 1
                removed += 1
            end
        end
    end
    return removed
end

local function unbanFromAllHouses()
    local total = 0
    local lots = getHouseLotsFolder()
    if lots then
        for _, lot in ipairs(lots:GetChildren()) do
            total += removeBanWallsInLot(lot)
        end
    end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("bannedplayers") then
            obj.CanCollide = false
            obj.Transparency = 1
            total += 1
        end
    end
    return total
end

Tabs.House:Section({ Title = "Auto Unban" })

Tabs.House:Button({
    Title = "Unban von allen Haeusern",
    Callback = function()
        local n = unbanFromAllHouses()
        notify("Unban", string.format("%d Bann-Barrieren entfernt", n))
    end,
})

Tabs.House:Toggle({
    Title = "Auto Unban (Loop)",
    Value = false,
    Callback = function(state)
        Hub.Toggles.AutoUnban = state
        if state then
            task.spawn(function()
                while Hub.Toggles.AutoUnban do
                    unbanFromAllHouses()
                    task.wait(3)
                end
            end)
        end
    end,
})

Tabs.House:Section({ Title = "House Security" })

Tabs.House:Button({
    Title = "Haus sperren (alle bannen)",
    Callback = function()
        local ph = RemoteResolver:get("PlayersHouse")
        if ph then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then pcall(function() ph:FireServer("BanPlayerFromHouse", p) end) end
            end
            notify("House", "Alle gebannt")
        end
    end,
})

Tabs.House:Button({
    Title = "Haus entsperren (alle entbannen)",
    Callback = function()
        local ph = RemoteResolver:get("PlayersHouse")
        if ph then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then pcall(function() ph:FireServer("UnBanPlayerFromHouse", p) end) end
            end
            notify("House", "Alle entbannt")
        end
    end,
})

Tabs.House:Section({ Title = "House Teleports" })

Tabs.House:Slider({
    Title = "Haus-Nummer",
    Step = 1,
    Value = { Min = 1, Max = 35, Default = 1 },
    Callback = function(val) Hub.SelectedHouseLot = val end,
})

Tabs.House:Button({
    Title = "Zum Haus teleportieren",
    Callback = function()
        local lots = getHouseLotsFolder()
        local children = lots and lots:GetChildren()
        local lot = children and children[Hub.SelectedHouseLot]
        if lot then
            local part = lot.PrimaryPart or lot:FindFirstChildWhichIsA("BasePart", true)
            if part then
                teleportTo(part.CFrame * CFrame.new(0, 5, 0))
                notify("House", "Zu Lot " .. Hub.SelectedHouseLot)
                return
            end
        end
        teleportTo(Vector3.new(-33 + (Hub.SelectedHouseLot * 15), 4, -30))
    end,
})

local houseText = ""
Tabs.House:Input({
    Title = "Haus-Schild Text",
    Placeholder = "Text fuer das Hausschild",
    Value = "",
    Callback = function(val) houseText = val end,
})

Tabs.House:Button({
    Title = "Haus-Schild setzen",
    Callback = function()
        if fireRemote("RPHouseEvent", houseText) then
            notify("House", "Schild gesetzt")
        end
    end,
})

Tabs.House:Toggle({
    Title = "Loop Doorbell",
    Desc = "Klingelt dauerhaft an Tueren",
    Value = false,
    Callback = function(state)
        Hub.Toggles.Doorbell = state
        if state then
            task.spawn(function()
                while Hub.Toggles.Doorbell do
                    local hrp = getHRP()
                    if hrp then
                        for _, obj in ipairs(Workspace:GetDescendants()) do
                            if obj:IsA("BasePart") and (obj.Name:lower():find("doorbell") or obj.Name:lower():find("bell")) then
                                pcall(function()
                                    firetouchinterest(hrp, obj, 0)
                                end)
                                pcall(function()
                                    firetouchinterest(hrp, obj, 1)
                                end)
                            end
                        end
                    end
                    task.wait(2)
                end
            end)
        end
    end,
})

local function createChams(player)
    if player == LocalPlayer or not player.Character then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "Hub_Chams"
    highlight.FillColor = Color3.fromRGB(0, 255, 170)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.4
    highlight.OutlineTransparency = 0.1
    highlight.Adornee = player.Character
    highlight.Parent = player.Character
    table.insert(Hub.ESPObjects, highlight)
end

local function createBillboard(player)
    if player == LocalPlayer or not player.Character then return end
    local head = player.Character:FindFirstChild("Head")
    if not head or head:FindFirstChild("Hub_ESP") then return end

    local bb = Instance.new("BillboardGui")
    bb.Name = "Hub_ESP"
    bb.Adornee = head
    bb.Size = UDim2.new(0, 160, 0, 40)
    bb.StudsOffset = Vector3.new(0, 2.5, 0)
    bb.AlwaysOnTop = true

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextStrokeTransparency = 0.2
    nameLabel.TextSize = 13
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Text = player.Name
    nameLabel.Parent = bb

    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0.5, 0)
    distLabel.Position = UDim2.new(0, 0, 0.5, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.TextColor3 = Color3.fromRGB(0, 255, 160)
    distLabel.TextStrokeTransparency = 0.2
    distLabel.TextSize = 11
    distLabel.Font = Enum.Font.Gotham
    distLabel.Text = "Dist: ... | HP: 100%"
    distLabel.Parent = bb

    bb.Parent = head
    table.insert(Hub.ESPObjects, bb)

    task.spawn(function()
        while bb and bb.Parent do
            local myHRP = getHRP()
            local tHRP = getHRP(player)
            local hum = getHum(player)
            if myHRP and tHRP then
                local dist = math.floor((myHRP.Position - tHRP.Position).Magnitude)
                local hp = hum and math.floor((hum.Health / math.max(hum.MaxHealth, 1)) * 100) or 100
                distLabel.Text = string.format("%d studs  |  HP %d%%", dist, hp)
            end
            task.wait(0.25)
        end
    end)
end

Tabs.Visuals:Section({ Title = "Player ESP" })

Tabs.Visuals:Toggle({
    Title = "Player Box ESP (Chams)",
    Value = false,
    Callback = function(state)
        Hub.Toggles.Chams = state
        if state then
            for _, p in ipairs(Players:GetPlayers()) do createChams(p) end
            Hub.Connections.ChamsAdded = Players.PlayerAdded:Connect(function(p)
                p.CharacterAdded:Connect(function()
                    task.wait(1)
                    if Hub.Toggles.Chams then createChams(p) end
                end)
            end)
        else
            if Hub.Connections.ChamsAdded then
                Hub.Connections.ChamsAdded:Disconnect()
                Hub.Connections.ChamsAdded = nil
            end
            for _, obj in ipairs(Hub.ESPObjects) do
                if obj and obj:IsA("Highlight") then obj:Destroy() end
            end
        end
    end,
})

Tabs.Visuals:Toggle({
    Title = "Name & Distance ESP",
    Value = false,
    Callback = function(state)
        Hub.Toggles.DistanceESP = state
        if state then
            for _, p in ipairs(Players:GetPlayers()) do createBillboard(p) end
            Hub.Connections.ESPAdded = Players.PlayerAdded:Connect(function(p)
                p.CharacterAdded:Connect(function()
                    task.wait(1)
                    if Hub.Toggles.DistanceESP then createBillboard(p) end
                end)
            end)
        else
            if Hub.Connections.ESPAdded then
                Hub.Connections.ESPAdded:Disconnect()
                Hub.Connections.ESPAdded = nil
            end
            for _, obj in ipairs(Hub.ESPObjects) do
                if obj and obj:IsA("BillboardGui") then obj:Destroy() end
            end
        end
    end,
})

Tabs.Visuals:Section({ Title = "World Visuals" })

Tabs.Visuals:Toggle({
    Title = "X-Ray",
    Value = false,
    Callback = function(state)
        Hub.Toggles.XRay = state
        if state then
            Hub.XRaySaved = {}
            local myChar = LocalPlayer.Character
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.CanCollide and obj.Transparency < 0.5 then
                    if not myChar or not obj:IsDescendantOf(myChar) then
                        table.insert(Hub.XRaySaved, { part = obj, transparency = obj.Transparency })
                        obj.Transparency = 0.75
                    end
                end
            end
        else
            if Hub.XRaySaved then
                for _, entry in ipairs(Hub.XRaySaved) do
                    pcall(function() entry.part.Transparency = entry.transparency end)
                end
            end
            Hub.XRaySaved = nil
        end
    end,
})

Tabs.Visuals:Section({ Title = "Character Effects" })

local flameColors = { "White", "Orange", "Green", "Blue", "Purple", "Dark" }
Tabs.Visuals:Dropdown({
    Title = "Flame Aura Farbe",
    Values = flameColors,
    Value = Hub.SelectedFireColor,
    Callback = function(val) Hub.SelectedFireColor = val end,
})

Tabs.Visuals:Toggle({
    Title = "Flame Aura",
    Value = false,
    Callback = function(state)
        local hrp = getHRP()
        if not hrp then return end
        if state then
            local old = hrp:FindFirstChild("Hub_FireAura")
            if old then old:Destroy() end
            local fire = Instance.new("Fire")
            fire.Name = "Hub_FireAura"
            local pal = FLAME_PALETTES[Hub.SelectedFireColor] or FLAME_PALETTES.White
            fire.Color = pal.Color
            fire.SecondaryColor = pal.Secondary
            fire.Size = 6
            fire.Heat = 9
            fire.Parent = hrp
            table.insert(Hub.ActiveObjects, fire)
        else
            local fire = hrp:FindFirstChild("Hub_FireAura")
            if fire then fire:Destroy() end
        end
    end,
})

Tabs.Visuals:Toggle({
    Title = "Halo Effect",
    Value = false,
    Callback = function(state)
        local head = getChar() and getChar():FindFirstChild("Head")
        if not head then return end
        if state then
            local ring = Instance.new("Part")
            ring.Name = "Hub_Halo"
            ring.Shape = Enum.PartType.Cylinder
            ring.Size = Vector3.new(0.2, 3, 3)
            ring.Material = Enum.Material.Neon
            ring.Color = Color3.fromRGB(0, 255, 200)
            ring.CanCollide = false
            ring.CFrame = head.CFrame * CFrame.new(0, 1.8, 0) * CFrame.Angles(0, 0, math.rad(90))
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = head
            weld.Part1 = ring
            weld.Parent = ring
            ring.Parent = head
            table.insert(Hub.ActiveObjects, ring)
        else
            local ring = head:FindFirstChild("Hub_Halo")
            if ring then ring:Destroy() end
        end
    end,
})

Tabs.Outfits:Section({ Title = "Outfit Stealer" })

local OutfitDropdown = Tabs.Outfits:Dropdown({
    Title = "Spieler auswaehlen",
    Values = getPlayerList(),
    Value = "None",
    Callback = function(val) Hub.OutfitTargetName = val end,
})

local function stealOutfit(targetName)
    local target = getPlayerByName(targetName)
    if not target then notify("Outfits", "Erst Spieler auswaehlen") return end
    local tChar = target.Character
    local myChar = LocalPlayer.Character
    if not tChar or not myChar then notify("Outfits", "Character nicht gefunden") return end
    local tHum = tChar:FindFirstChildOfClass("Humanoid")
    local myHum = myChar:FindFirstChildOfClass("Humanoid")
    if not tHum or not myHum then notify("Outfits", "Humanoid nicht gefunden") return end

    local ok = pcall(function()
        myHum:ApplyDescription(tHum:GetAppliedDescription())
    end)

    if ok then
        task.wait(0.3)
        local au = RemoteResolver:get("AvatarUpdate")
        if au then
            pcall(function() au:FireServer(myHum:GetAppliedDescription()) end)
        end
        notify("Outfits", "Outfit von " .. target.Name .. " gestohlen")
    else
        local copied = 0
        for _, className in ipairs({ "Shirt", "Pants", "ShirtGraphic" }) do
            local src = tChar:FindFirstChildOfClass(className)
            if src then
                local dst = myChar:FindFirstChildOfClass(className)
                if dst then dst:Destroy() end
                local clone = src:Clone()
                clone.Parent = myChar
                copied += 1
            end
        end
        for _, acc in ipairs(tChar:GetChildren()) do
            if acc:IsA("Accessory") then
                local existing = myChar:FindFirstChild(acc.Name)
                if existing then existing:Destroy() end
                local clone = acc:Clone()
                clone.Parent = myChar
                copied += 1
            end
        end
        local tBC = tChar:FindFirstChildOfClass("BodyColors")
        local mBC = myChar:FindFirstChildOfClass("BodyColors")
        if tBC and mBC then
            mBC.HeadColor3 = tBC.HeadColor3
            mBC.TorsoColor3 = tBC.TorsoColor3
            mBC.LeftArmColor3 = tBC.LeftArmColor3
            mBC.RightArmColor3 = tBC.RightArmColor3
            mBC.LeftLegColor3 = tBC.LeftLegColor3
            mBC.RightLegColor3 = tBC.RightLegColor3
            copied += 1
        end
        if copied > 0 then
            notify("Outfits", "Outfit kopiert (" .. copied .. " Teile, lokal)")
        else
            notify("Outfits", "Outfit-Kopie fehlgeschlagen")
        end
    end
end

Tabs.Outfits:Button({ Title = "Outfit stealen", Callback = function() stealOutfit(Hub.OutfitTargetName) end })

Tabs.Outfits:Button({
    Title = "Ziel-Outfit stealen",
    Callback = function()
        if not Hub.TargetPlayer then notify("Outfits", "Erst Ziel im Target-Tab waehlen") return end
        stealOutfit(Hub.TargetPlayer.Name)
    end,
})

Tabs.Outfits:Section({ Title = "Special Effects" })

Tabs.Outfits:Button({
    Title = "Headless",
    Callback = function()
        local hum = getHum()
        if not hum then return end
        local ok = pcall(function()
            local desc = hum:GetAppliedDescription()
            desc.Head = 0
            hum:ApplyDescription(desc)
        end)
        if not ok then
            local head = getChar() and getChar():FindFirstChild("Head")
            if head then
                for _, face in ipairs(head:GetChildren()) do
                    if face:IsA("Decal") then face.Transparency = 1 end
                end
                head.Transparency = 1
            end
        end
        notify("Outfits", "Headless aktiviert")
    end,
})

Tabs.Outfits:Button({
    Title = "Korblox",
    Callback = function()
        local hum = getHum()
        if not hum then return end
        local ok = pcall(function()
            local desc = hum:GetAppliedDescription()
            desc.RightLeg = 90142905
            hum:ApplyDescription(desc)
        end)
        notify("Outfits", ok and "Korblox aktiviert" or "Korblox fehlgeschlagen")
    end,
})

Tabs.Outfits:Section({ Title = "Custom Outfits" })

local PRESET_STYLES = {
    ["Midnight Enforcer"] = { Shirt = 10185794567, Pants = 10185802213 },
    ["Cyber Soldier"] = { Shirt = 8295628172, Pants = 8295632194 },
    ["Gold Luxury"] = { Shirt = 6982405781, Pants = 6982408922 },
}

for name, outfit in pairs(PRESET_STYLES) do
    Tabs.Outfits:Button({
        Title = name,
        Callback = function()
            local char = getChar()
            if not char then return end
            local shirt = char:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", char)
            local pants = char:FindFirstChildOfClass("Pants") or Instance.new("Pants", char)
            shirt.ShirtTemplate = "rbxassetid://" .. outfit.Shirt
            pants.PantsTemplate = "rbxassetid://" .. outfit.Pants
            notify("Outfits", name .. " equipped")
        end,
    })
end

Tabs.Music:Section({ Title = "Boombox" })

local customSoundId = "1843559048"
Tabs.Music:Input({
    Title = "Song ID",
    Placeholder = "Roblox Sound ID eingeben...",
    Value = "",
    Callback = function(val) customSoundId = val end,
})

local function playLocal(id)
    local hrp = getHRP()
    if not hrp then return end
    local old = hrp:FindFirstChild("Hub_Music")
    if old then old:Destroy() end
    local sound = Instance.new("Sound")
    sound.Name = "Hub_Music"
    sound.SoundId = "rbxassetid://" .. id
    sound.Volume = 2
    sound.Looped = true
    sound.Parent = hrp
    sound:Play()
    return sound
end

Tabs.Music:Button({
    Title = "Musik abspielen",
    Callback = function()
        local id = tonumber(customSoundId)
        if not id then notify("Music", "Ungueltige Song ID") return end
        playLocal(id)
        notify("Music", "Spielt Sound ID " .. id)
    end,
})

Tabs.Music:Button({
    Title = "Musik stoppen",
    Callback = function()
        local hrp = getHRP()
        local sound = hrp and hrp:FindFirstChild("Hub_Music")
        if sound then
            sound:Stop()
            sound:Destroy()
            notify("Music", "Musik gestoppt")
        end
    end,
})

Tabs.Music:Button({
    Title = "Boombox equippen",
    Desc = "Holt die Boombox und equippt sie",
    Callback = function()
        invokeRemote("Tool", "PickingTools", "Boombox")
        task.wait(0.5)
        local hum = getHum()
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        local tool = bp and bp:FindFirstChild("Boombox")
        if hum and tool then
            hum:EquipTool(tool)
            notify("Music", "Boombox equipped")
        else
            notify("Music", "Boombox nicht gefunden")
        end
    end,
})

Tabs.Music:Section({ Title = "Track Library" })

for title, id in pairs(AUDIO_TRACKS) do
    Tabs.Music:Button({
        Title = "Play " .. title,
        Callback = function()
            playLocal(id)
            notify("Music", "Now Playing: " .. title)
        end,
    })
end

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
    if not hoverSelected then return end
    if viewConn then viewConn:Disconnect() end
    autoView = true
    viewConn = RunService.RenderStepped:Connect(function()
        if not autoView then return end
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
    if hovering then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end

    hovering = true
    wasAnchored = root.Anchored
    wasPlatformStand = hum.PlatformStand
    hum.PlatformStand = true
    root.Anchored = true

    hoverConn = RunService.Heartbeat:Connect(function()
        if not hovering then return end
        local target = hoverSelected and Players:FindFirstChild(hoverSelected)
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not target or not myRoot then return end
        local targetChar = target.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        if not targetRoot then return end
        local pos = targetRoot.Position + Vector3.new(0, hoverHeight, 0)
        myRoot.CFrame = CFrame.new(pos, pos + targetRoot.CFrame.LookVector)
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

Tabs.Hover:Section({ Title = "Hover by CoolStudios" })

HoverDropdown = Tabs.Hover:Dropdown({
    Title = "Spieler",
    Values = getPlayerList(),
    Callback = function(value)
        hoverSelected = value
        if autoView then startView() end
    end,
})

Tabs.Hover:Slider({
    Title = "Hoehe (Studs)",
    Range = { -80, 975 },
    Increment = 5,
    Value = hoverHeight,
    Callback = function(value)
        hoverHeight = value
    end,
})

Tabs.Hover:Toggle({
    Title = "Auto View",
    Value = false,
    Callback = function(value)
        if value then
            if not hoverSelected then notify("Auto View", "Erst Spieler waehlen") return end
            startView()
        else
            restoreCamera()
        end
    end,
})

Tabs.Hover:Toggle({
    Title = "Ueber Spieler schweben",
    Value = false,
    Callback = function(value)
        if value then
            if not hoverSelected then notify("Hover", "Erst Spieler waehlen") return end
            startHover()
        else
            stopHover()
        end
    end,
})

Tabs.Hover:Button({
    Title = "Hover stoppen & Kamera zuruecksetzen",
    Callback = function()
        stopHover()
        restoreCamera()
    end,
})

Tabs.World:Section({ Title = "Tageszeit" })

Tabs.World:Button({
    Title = "Tag",
    Callback = function()
        Lighting.ClockTime = 14
        notify("Welt", "Tag eingestellt")
    end,
})

Tabs.World:Button({
    Title = "Nacht",
    Callback = function()
        Lighting.ClockTime = 0
        notify("Welt", "Nacht eingestellt")
    end,
})

Tabs.World:Section({ Title = "Beleuchtung" })

Tabs.World:Button({
    Title = "Fullbright",
    Callback = function()
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        notify("Welt", "Fullbright aktiviert")
    end,
})

Tabs.World:Button({
    Title = "Remove Fog",
    Callback = function()
        Lighting.FogEnd = 1e6
        Lighting.FogStart = 1e6
        notify("Welt", "Nebel entfernt")
    end,
})

Tabs.Settings:Section({ Title = "Info & Diagnose" })

Tabs.Settings:Paragraph({
    Title = "Credits",
    Desc = "Brookhaven Hub v" .. Hub.Version .. "\nHover & Original: CoolStudios\nDynamic Remotes: ZeroHub Team",
})

Tabs.Settings:Paragraph({
    Title = "Loader-Status",
    Desc = libLog.lastInfo,
})

Tabs.Settings:Button({
    Title = "Remotes neu scannen",
    Desc = "Nach einem Brookhaven-Update ausfuehren",
    Callback = function()
        RemoteResolver:scan()
        local found, missing = RemoteResolver:statusReport()
        if #missing == 0 then
            notify("Remotes", "Alle " .. #found .. " Remotes gefunden")
        else
            notify("Remotes", #missing .. " Remotes fehlen (siehe F9)")
        end
    end,
})

Tabs.Settings:Button({
    Title = "Remote-Diagnose in Konsole (F9)",
    Callback = function()
        local found, missing = RemoteResolver:statusReport()
        print("===== BROOKHAVEN HUB REMOTE-DIAGNOSE =====")
        print("Gefunden: " .. table.concat(found, ", "))
        print("Fehlen: " .. table.concat(missing, ", "))
        print("UI-Lib: " .. libLog.lastInfo)
        print("Versucht: " .. table.concat(libLog.tried, " | "))
        print("==========================================")
        notify("Remotes", "Diagnose in Konsole (F9)")
    end,
})

Tabs.Settings:Section({ Title = "Aktionen" })

Tabs.Settings:Button({
    Title = "Alles stoppen",
    Callback = function()
        stopHover()
        restoreCamera()
        for _, conn in pairs(Hub.Connections) do
            pcall(function() conn:Disconnect() end)
        end
        Hub.Toggles = {}
        flingActive = false
        autoKillActive = false
        autoPropRain = false
        notify("Brookhaven Hub", "Alle Features gestoppt")
    end,
})

Tabs.Settings:Button({
    Title = "Unload",
    Callback = function()
        stopHover()
        restoreCamera()
        for _, conn in pairs(Hub.Connections) do
            pcall(function() conn:Disconnect() end)
        end
        for _, obj in ipairs(Hub.ESPObjects) do
            pcall(function() obj:Destroy() end)
        end
        for _, obj in ipairs(Hub.ActiveObjects) do
            pcall(function() obj:Destroy() end)
        end
        pcall(function()
            if Window.Unload then
                Window:Unload()
            elseif Window.Destroy then
                Window:Destroy()
            end
        end)
    end,
})

LocalPlayer.CharacterAdded:Connect(function()
    stopHover()
    if autoView then
        task.wait(0.5)
        startView()
    end
    if Hub.Toggles.AutoUnban then
        task.wait(1)
        unbanFromAllHouses()
    end
end)

LocalPlayer.CharacterRemoving:Connect(stopHover)

LocalPlayer.Idled:Connect(function()
    if Hub.Toggles.AntiAFK ~= false then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end
end)

Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    if hoverSelected and not Players:FindFirstChild(hoverSelected) then
        hoverSelected = nil
        stopHover()
        restoreCamera()
    end
    refreshPlayerListDropdown()
    pcall(function()
        if HoverDropdown and HoverDropdown.Refresh then
            HoverDropdown:Refresh(getPlayerList())
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    if hoverSelected == player.Name then
        hoverSelected = nil
        stopHover()
        restoreCamera()
    end
    if Hub.TargetPlayer == player then Hub.TargetPlayer = nil end
    task.defer(function()
        refreshPlayerListDropdown()
        pcall(function()
            if HoverDropdown and HoverDropdown.Refresh then
                HoverDropdown:Refresh(getPlayerList())
            end
            if OutfitDropdown and OutfitDropdown.Refresh then
                OutfitDropdown:Refresh(getPlayerList())
            end
        end)
    end)
end)

task.spawn(function()
    while task.wait(60) do
        local anyValid = false
        for _, r in pairs(RemoteResolver.cache) do
            if r and r.Parent then
                anyValid = true
                break
            end
        end
        if not anyValid then
            RemoteResolver:scan()
        end
    end
end)

notify("Brookhaven Hub", "v" .. Hub.Version .. " geladen | by CoolStudios", 4)
