local Hub = {
    Version = "3.0.1",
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

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

for _, p in ipairs({CoreGui, (gethui and gethui())}) do
    if p then
        for _, c in ipairs(p:GetChildren()) do
            if c.Name == "WindUI" or c.Name:sub(1, 7) == "WindUI/" or c.Name == "Rayfield" or c.Name:sub(1, 8) == "Rayfield" then
                pcall(function() c:Destroy() end)
            end
        end
    end
end

local function requestFunc(...)
    if type(request) == "function" then return request(...) end
    if type(http_request) == "function" then return http_request(...) end
    if type(syn) == "table" and type(syn.request) == "function" then return syn.request(...) end
    if type(http) == "table" and type(http.request) == "function" then return http.request(...) end
    return nil
end

local function loadRayfield()
    local endpoints = {
        "https://sirius.menu/gen2",
        "https://github.com/SiriusSoftwareLtd/rayfield-gen2/releases/latest/download/bundled.luau",
        "https://github.com/SiriusSoftwareLtd/rayfield-gen2/releases/download/1.2.6/bundled.luau",
        "https://raw.githubusercontent.com/SiriusSoftwareLtd/rayfield-gen2/main/bundled.luau",
    }
    for _, url in ipairs(endpoints) do
        local src = nil
        local ok, res = pcall(function() return game:HttpGet(url) end)
        if ok and type(res) == "string" and #res > 1000 then
            src = res
        end
        if not src and requestFunc then
            local ok2, res2 = pcall(requestFunc, { Url = url, Method = "GET" })
            if ok2 and type(res2) == "table" and type(res2.Body) == "string" and #res2.Body > 1000 then
                src = res2.Body
            end
        end
        if src then
            local loadOk, lib = pcall(function() return loadstring(src)() end)
            if loadOk and type(lib) == "table" and type(lib.CreateWindow) == "function" then
                return lib
            end
        end
    end
    error("Rayfield Gen2 konnte nicht geladen werden", 0)
end

local Rayfield = loadRayfield()
local Window

local Remotes = setmetatable({}, {
    __index = function(t, k)
        local re = ReplicatedStorage:FindFirstChild("RE") or ReplicatedStorage:WaitForChild("RE", 2)
        if not re then return nil end
        local map = {
            RPNameText = "1RPNam1eTex1t",
            RPNameColor = "1RPNam1eColo1r",
            Tool = "1Too1l",
            ClearTools = "1Clea1rTool1s",
            AvatarUpdate = "1Updat1eAvata1r",
            BabyFollow = "1Bab1yFollo1w",
            Car = "1Ca1r",
            PlayersCar = "1Player1sCa1r",
            PlayersHouse = "1Player1sHous1e",
            RPHouseEvent = "1RPHous1eEven1t",
            RPHouseColor = "1RPHous1eEven1tColo1r",
            PlayerTrigger = "1Playe1rTrigge1rEven1t",
            Props = "Props",
        }
        local remoteName = map[k] or k
        local r = re:FindFirstChild(remoteName)
        if r then rawset(t, k, r) end
        return r
    end
})

local function notify(title, content, duration)
    local done = false
    local data = {
        Title = title or "Brookhaven Hub",
        Content = content or "",
        Duration = duration or 2.5,
    }
    pcall(function()
        if Window and Window.Notify then
            Window:Notify(data)
            done = true
        end
    end)
    if not done then
        pcall(function()
            if Rayfield and Rayfield.Notify then
                Rayfield:Notify(data)
            end
        end)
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

local function equipToolByName(name, count)
    count = count or 1
    if Remotes.Tool then
        for _ = 1, count do
            task.spawn(function()
                pcall(function()
                    Remotes.Tool:InvokeServer("PickingTools", name)
                end)
            end)
        end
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
    White = { Color = Color3.fromRGB(255, 255, 255), Secondary = Color3.fromRGB(180, 180, 180) },
    Orange = { Color = Color3.fromRGB(255, 120, 20), Secondary = Color3.fromRGB(200, 50, 0) },
    Green = { Color = Color3.fromRGB(40, 255, 60), Secondary = Color3.fromRGB(0, 160, 20) },
    Blue = { Color = Color3.fromRGB(20, 160, 255), Secondary = Color3.fromRGB(0, 70, 200) },
    Purple = { Color = Color3.fromRGB(190, 50, 255), Secondary = Color3.fromRGB(110, 0, 160) },
    Dark = { Color = Color3.fromRGB(20, 20, 20), Secondary = Color3.fromRGB(5, 5, 5) },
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
        },
    }
    for _, cfg in ipairs(configs) do
        local ok, win = pcall(function() return Rayfield:CreateWindow(cfg) end)
        if ok and win then
            return win
        end
    end
    error("Rayfield Window konnte nicht erstellt werden", 0)
end

Window = createWindowSafe()

if Window and not Window.Destroy then
    Window.Destroy = function(self)
        if self.Unload then
            self:Unload()
        end
    end
end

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
            Callback = props.Callback,
        })
        if ctrl and not ctrl.Set then
            function ctrl:Set(val, skipCallback)
                if type(val) ~= "boolean" then
                    val = not not val
                end
                self.value = val
                if not skipCallback and self.callback then
                    pcall(function() self.callback(self.value) end)
                end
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
        end
        if defVal == nil and type(props.Value) == "number" then
            defVal = props.Value
        end
        if defVal == nil then
            defVal = tonumber(props.Default) or tonumber(props.CurrentValue) or minVal
        end
        local ctrl = rawTab:CreateSlider({
            Name = props.Title or props.Name or "Slider",
            Description = props.Desc or props.Description,
            Range = { minVal, maxVal },
            Increment = stepVal,
            Value = defVal,
            CurrentValue = defVal,
            Callback = props.Callback,
        })
        if ctrl then
            if not ctrl.Set then
                function ctrl:Set(val)
                    self.value = tonumber(val) or minVal
                end
            end
            if not ctrl.SetValue then
                ctrl.SetValue = ctrl.Set
            end
        end
        return ctrl
    end

    function wrapped:Dropdown(props)
        props = props or {}
        local opts = props.Values or props.Options or {}
        local defVal = props.Value
        if defVal == nil then
            defVal = props.Default
        end
        if defVal == nil then
            defVal = props.CurrentOption
        end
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
            Callback = props.Callback,
        })
        if ctrl then
            if not ctrl.Select then
                ctrl.Select = ctrl.Set
            end
            if not ctrl.SetValue then
                ctrl.SetValue = ctrl.Set
            end
            if not ctrl.Refresh and ctrl.Clear then
                ctrl.Refresh = function(self, newOptions)
                    pcall(function() self:Clear() end)
                end
            end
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
        local ok, ctrl = pcall(function()
            return rawTab:CreateSection({
                Name = props.Title or props.Name or "Section",
            })
        end)
        if not ok then
            pcall(function()
                rawTab:CreateSection(props.Title or props.Name or "Section")
            end)
        end
        return ctrl
    end

    function wrapped:Paragraph(props)
        props = props or {}
        local name = props.Title or props.Name or ""
        local text = props.Desc or props.Text or props.Content or ""
        local ok, ctrl = pcall(function()
            return rawTab:CreateText({
                Name = name,
                Text = text,
            })
        end)
        if not ok or not ctrl then
            ok, ctrl = pcall(function()
                return rawTab:CreateParagraph({
                    Title = name,
                    Content = text,
                })
            end)
        end
        if ctrl and not ctrl.SetDesc then
            ctrl.SetDesc = function(self, desc)
                pcall(function() self:Set(tostring(desc or "")) end)
            end
        end
        return ctrl
    end

    function wrapped:ColorPicker(props)
        props = props or {}
        if type(rawTab.CreateColorPicker) == "function" then
            return rawTab:CreateColorPicker(props)
        end
        return nil
    end

    function wrapped:Select()
        if rawTab.Select then
            pcall(function() rawTab:Select() end)
        end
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

Window.Tab = function(self, props)
    return createTab(props)
end

local Tabs = {
    Dashboard = createTab({ Title = "Dashboard", Icon = "home" }),
    Player = createTab({ Title = "Player", Icon = "user" }),
    Teleports = createTab({ Title = "Teleports", Icon = "map-pin" }),
    Items = createTab({ Title = "Items & Dupe", Icon = "package" }),
    Vehicles = createTab({ Title = "Vehicles", Icon = "car" }),
    Target = createTab({ Title = "Target & Troll", Icon = "crosshair" }),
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

pcall(function()
    Tabs.Dashboard:Select()
end)

Tabs.Dashboard:Button({
    Title = "Copy Discord",
    Desc = "Kopiert den Invite-Link in die Zwischenablage",
    Callback = function()
        local clip = setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set)
        if clip then
            pcall(clip, DISCORD_LINK)
            notify("Discord", "Invite-Link kopiert")
        else
            notify("Clipboard", "Zwischenablage nicht unterstützt")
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
    Desc = "Verbindet dich mit demselben Server neu",
    Callback = function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end,
})

Tabs.Dashboard:Button({
    Title = "Server Hop",
    Desc = "Sucht und betritt einen anderen öffentlichen Server",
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
                notify("Clipboard", "Zwischenablage nicht unterstützt")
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
    Desc = "Setzt die Laufgeschwindigkeit auf Standard (16)",
    Callback = function()
        Hub.SavedWalkSpeed = 16
        local hum = getHum()
        if hum then hum.WalkSpeed = 16 end
        notify("Player", "WalkSpeed zurueckgesetzt")
    end,
})

Tabs.Player:Button({
    Title = "JumpPower zuruecksetzen",
    Desc = "Setzt die Sprungkraft auf Standard (50)",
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
    Desc = "Stoppt alle aktuell laufenden Animationen",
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
    Desc = "Unendlich in der Luft springen",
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
    Desc = "Durch Waende und Tueren laufen",
    Value = false,
    Callback = function(state)
        Hub.Toggles.Noclip = state
        if state then
            Hub.Connections.Noclip = RunService.Stepped:Connect(function()
                if not Hub.Toggles.Noclip then return end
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
    Desc = "Verhindert, dass du dich hinsetzt",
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
    Desc = "Strg gedrueckt halten und klicken zum Teleportieren",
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
        if not Remotes.RPNameText then notify("RP Name", "Remote nicht gefunden") return end
        if rpNameInput == "" then notify("RP Name", "Erst Namen eingeben") return end
        Remotes.RPNameText:FireServer(rpNameInput)
        notify("RP Name", "Name gesetzt: " .. rpNameInput)
    end,
})

Tabs.Player:Button({
    Title = "Empty Name",
    Desc = "Leert den sichtbaren RP Namen",
    Callback = function()
        if Remotes.RPNameText then
            Remotes.RPNameText:FireServer(" ")
            notify("RP Name", "Name geleert")
        end
    end,
})

Tabs.Player:Button({
    Title = "Empty Bio",
    Desc = "Leert die RP Bio",
    Callback = function()
        if Remotes.RPNameText then
            Remotes.RPNameText:FireServer("​")
            notify("RP Bio", "Bio geleert")
        end
    end,
})

Tabs.Player:Toggle({
    Title = "Rainbow RP Name",
    Desc = "Wechselt den RP Namen durch alle Farben",
    Value = false,
    Callback = function(state)
        Hub.Toggles.RainbowName = state
        if state then
            task.spawn(function()
                while Hub.Toggles.RainbowName do
                    if Remotes.RPNameColor then
                        pcall(function()
                            Remotes.RPNameColor:FireServer(Color3.fromHSV(tick() % 5 / 5, 1, 1))
                        end)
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
    Desc = "Teleportiert dich zurueck, bevor du ins Void faellst",
    Value = false,
    Callback = function(state)
        Hub.Toggles.AntiVoid = state
        if state then
            Hub.Connections.AntiVoid = RunService.Heartbeat:Connect(function()
                if not Hub.Toggles.AntiVoid then return end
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
    Desc = "Stoppt externe Flings auf deinen Charakter",
    Value = false,
    Callback = function(state)
        Hub.Toggles.AntiFling = state
        if state then
            Hub.Connections.AntiFling = RunService.Heartbeat:Connect(function()
                if not Hub.Toggles.AntiFling then return end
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
    Desc = "Verhindert das automatische Hinsetzen",
    Value = false,
    Callback = function(state)
        Hub.Toggles.ProtectionSit = state
        if state then
            Hub.Connections.ProtectionSit = RunService.Heartbeat:Connect(function()
                if not Hub.Toggles.ProtectionSit then return end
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
    Desc = "Verhindert den AFK-Kick von Roblox",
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
        selectedSecret = type(val) == "table" and val[1] or val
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
        selectedTown = type(val) == "table" and val[1] or val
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
    Desc = "Anzahl der Kopien",
    Step = 1,
    Value = { Min = 1, Max = 100, Default = 25 },
    Callback = function(val)
        Hub.DupeAmount = val
    end,
})

local dupeItemsList = {
    "Equipped Tool",
    "ChainSaw",
    "MoneyGun",
    "Cannon",
    "NuclearBarrel",
    "Crystals",
    "SnowballCannon",
    "SuperCannon",
    "DuffleBagMoney",
}

Tabs.Items:Dropdown({
    Title = "Item zum Duplizieren",
    Values = dupeItemsList,
    Value = Hub.SelectedDupeItem,
    Callback = function(val)
        Hub.SelectedDupeItem = type(val) == "table" and val[1] or val
    end,
})

Tabs.Items:Button({
    Title = "Selected Item duplizieren",
    Desc = "Erstellt Kopien asynchron ohne Delay",
    Callback = function()
        if not Remotes.Tool then return end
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
                pcall(function()
                    Remotes.Tool:InvokeServer("PickingTools", targetName)
                end)
            end)
        end
        notify("Dupe", string.format("%d Kopien von %s erstellt", Hub.DupeAmount, targetName))
    end,
})

Tabs.Items:Button({
    Title = "Alle Backpack-Items duplizieren",
    Callback = function()
        if not Remotes.Tool then return end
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
                    pcall(function()
                        Remotes.Tool:InvokeServer("PickingTools", name)
                    end)
                end)
            end
        end
        notify("Dupe", string.format("%d Item-Typen dupliziert", #found))
    end,
})

Tabs.Items:Button({
    Title = "Alle Items holen",
    Desc = "Holt alle fehlenden Items ins Backpack",
    Callback = function()
        local toolRemote = Remotes.Tool
        if not toolRemote then
            notify("Items", "Tool-Remote nicht gefunden")
            return
        end
        local playerBackpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        local playerCharacter = LocalPlayer.Character

        local count = 0
        for _, toolName in ipairs(ALL_GAME_TOOLS) do
            task.spawn(function()
                local hasTool = (playerBackpack and playerBackpack:FindFirstChild(toolName)) or (playerCharacter and playerCharacter:FindFirstChild(toolName))
                if not hasTool then
                    pcall(function()
                        toolRemote:InvokeServer("PickingTools", toolName)
                    end)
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
        if Remotes.ClearTools then Remotes.ClearTools:FireServer() end
        if LocalPlayer.Backpack then
            for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if t:IsA("Tool") then t:Destroy() end
            end
        end
        notify("Items", "Inventar geleert")
    end,
})

Tabs.Items:Section({ Title = "Prop Trails" })

local TRAIL_PROPS = {
    "Blocks", "Fire", "Bunkers", "Snowman", "Trampoline", "Horses", "Dogs", "Blue Lights"
}

Tabs.Items:Dropdown({
    Title = "Prop fuer Trail",
    Values = TRAIL_PROPS,
    Value = Hub.SelectedProp,
    Callback = function(val)
        Hub.SelectedProp = type(val) == "table" and val[1] or val
    end,
})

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

Tabs.Vehicles:Section({ Title = "Car Speed & Handling" })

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

Tabs.Vehicles:Slider({
    Title = "Car Speed",
    Value = { Min = 10, Max = 300, Default = 45 },
    Callback = function(val)
        local _, seat = getLocalCar()
        if seat then seat.MaxSpeed = val end
    end,
})

Tabs.Vehicles:Toggle({
    Title = "Speed 3 in 1 (kein Gamepass)",
    Value = false,
    Callback = function(state)
        Hub.Toggles.CarBoost = state
        if state then
            Hub.Connections.CarBoost = RunService.Heartbeat:Connect(function()
                if not Hub.Toggles.CarBoost then return end
                local car, seat = getLocalCar()
                if seat and seat.Throttle ~= 0 then
                    seat.Torque = 999999
                    local forward = seat.CFrame.LookVector * (seat.Throttle * 1.5)
                    local root = car.PrimaryPart or seat
                    root.AssemblyLinearVelocity = Vector3.new(forward.X * 85, root.AssemblyLinearVelocity.Y, forward.Z * 85)
                end
            end)
        else
            if Hub.Connections.CarBoost then
                Hub.Connections.CarBoost:Disconnect()
                Hub.Connections.CarBoost = nil
            end
        end
    end,
})

Tabs.Vehicles:Toggle({
    Title = "Car Fly",
    Desc = "Auto mit WASD fliegen",
    Value = false,
    Callback = function(state)
        Hub.Toggles.CarFly = state
        local car, seat = getLocalCar()
        local root = car and (car.PrimaryPart or seat)
        if not root then return end

        if state then
            local bv = Instance.new("BodyVelocity")
            local bg = Instance.new("BodyGyro")
            bv.Name = "Hub_CarFlyBV"
            bg.Name = "Hub_CarFlyBG"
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
        else
            if Hub.Connections.CarFly then
                Hub.Connections.CarFly:Disconnect()
                Hub.Connections.CarFly = nil
            end
            for _, name in ipairs({"Hub_CarFlyBV", "Hub_CarFlyBG"}) do
                local inst = root:FindFirstChild(name)
                if inst then inst:Destroy() end
            end
        end
    end,
})

Tabs.Vehicles:Toggle({
    Title = "Auto Unflip",
    Value = false,
    Callback = function(state)
        Hub.Toggles.AutoRight = state
        if state then
            Hub.Connections.AutoRight = RunService.Heartbeat:Connect(function()
                if not Hub.Toggles.AutoRight then return end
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

Tabs.Vehicles:Section({ Title = "Car Lighting & Colors" })

Tabs.Vehicles:Button({
    Title = "Hazard Lights",
    Callback = function()
        if Remotes.Car then Remotes.Car:FireServer("HazardLights") end
    end,
})

Tabs.Vehicles:Button({
    Title = "Headlights",
    Callback = function()
        if Remotes.Car then Remotes.Car:FireServer("Headlights") end
    end,
})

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
                    if Remotes.Car then
                        Remotes.Car:FireServer("CarColor", Color3.fromHSV(hue, 1, 1))
                    end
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
            local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
            if root then
                pcall(function()
                    model:PivotTo(hrp.CFrame * CFrame.new(math.random(-15, 15), 3, math.random(-15, 15)))
                end)
            end
        end
        notify("Vehicles", "Alle Autos teleportiert")
    end,
})

Tabs.Vehicles:Button({
    Title = "Zum ersten Fahrzeug teleportieren",
    Desc = "Teleportiert dich zum naechsten Auto",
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
            notify("Vehicles", "Zum naechsten Fahrzeug teleportiert")
        else
            notify("Vehicles", "Kein Fahrzeug gefunden")
        end
    end,
})

Tabs.Vehicles:Button({
    Title = "Alle Spieler-Autos entfernen",
    Desc = "Entfernt Autos lokal (nur fuer dich sichtbar)",
    Callback = function()
        local n = 0
        local mySeat = getLocalCar()
        for _, model in ipairs(getAllVehicles()) do
            if not mySeat or model ~= mySeat then
                pcall(function()
                    model:Destroy()
                    n += 1
                end)
            end
        end
        notify("Vehicles", n .. " Fahrzeuge entfernt (lokal)")
    end,
})

Tabs.Vehicles:Button({
    Title = "Alle Pferde zu mir",
    Callback = function()
        local hrp = getHRP()
        if not hrp then return end
        for _, v in ipairs(Workspace:GetChildren()) do
            if v:IsA("Model") and v.Name:lower():find("horse") then
                local root = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
                if root then
                    pcall(function()
                        v:PivotTo(hrp.CFrame * CFrame.new(math.random(-10, 10), 2, math.random(-10, 10)))
                    end)
                end
            end
        end
        notify("Vehicles", "Alle Pferde teleportiert")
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

Tabs.Target:Section({ Title = "Zielspieler waehlen" })

local PlayerDropdown = Tabs.Target:Dropdown({
    Title = "Spielerliste",
    Values = getPlayerList(),
    Value = "None",
    Callback = function(selected)
        Hub.TargetPlayer = getPlayerByName(type(selected) == "table" and selected[1] or selected)
    end,
})

local function refreshPlayerListDropdown()
    pcall(function()
        local list = getPlayerList()
        local current = Hub.TargetPlayer and Hub.TargetPlayer.Name or "None"
        if not table.find(list, current) then current = "None" end
        if PlayerDropdown and PlayerDropdown.Refresh then
            PlayerDropdown:Refresh(list, current)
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
            notify("Target", "Teleportiert zu " .. Hub.TargetPlayer.Name)
        end
    end,
})

Tabs.Target:Toggle({
    Title = "Follow Player",
    Desc = "Folgt dem Zielspieler automatisch",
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
    Title = "Spectate Player",
    Value = false,
    Callback = function(state)
        if state then
            if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
            local hum = getHum(Hub.TargetPlayer)
            if hum then Camera.CameraSubject = hum end
        else
            local hum = getHum()
            if hum then Camera.CameraSubject = hum end
        end
    end,
})

Tabs.Target:Section({ Title = "Orbit Player" })

Tabs.Target:Slider({
    Title = "Orbit Radius",
    Step = 1,
    Value = { Min = 3, Max = 30, Default = 6 },
    Callback = function(val)
        Hub.OrbitRadius = val
    end,
})

Tabs.Target:Slider({
    Title = "Orbit Speed",
    Step = 1,
    Value = { Min = 1, Max = 15, Default = 4 },
    Callback = function(val)
        Hub.OrbitSpeed = val
    end,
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

Tabs.Target:Section({ Title = "Kill System" })

local flingActive = false
local flingCooldown = {}

local function skidFling(player)
    if player == LocalPlayer then return false end
    if flingCooldown[player] and tick() - flingCooldown[player] < 1 then return false end
    flingCooldown[player] = tick()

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

Tabs.Target:Button({
    Title = "Kill Target",
    Desc = "Fling-Kill auf den Zielspieler",
    Callback = function()
        if not Hub.TargetPlayer then notify("Kill", "Erst Ziel waehlen") return end
        task.spawn(function()
            if skidFling(Hub.TargetPlayer) then
                notify("Kill", "Kill auf " .. Hub.TargetPlayer.Name .. " ausgefuehrt")
            else
                notify("Kill", "Ziel nicht erreichbar")
            end
        end)
    end,
})

Tabs.Target:Button({
    Title = "Kill All",
    Desc = "Fling-Kill auf alle Spieler im Server",
    Callback = function()
        if flingActive then return end
        flingActive = true
        notify("Kill", "Kill All gestartet")
        task.spawn(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    pcall(function() skidFling(p) end)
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
    Desc = "Toetet das Ziel automatisch, sobald es in Reichweite ist",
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

Tabs.Target:Toggle({
    Title = "Fling Aura (Kill Aura)",
    Desc = "Flings automatisch alle Spieler in der Naehe",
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
                                        task.spawn(function() skidFling(p) end)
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

Tabs.Target:Section({ Title = "Bring & Catch System" })

Tabs.Target:Button({
    Title = "Bring Target",
    Desc = "Holt den Zielspieler zu dir",
    Callback = function()
        if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
        local tHum = getHum(Hub.TargetPlayer)
        local myHRP = getHRP()
        if tHum and myHRP then
            tHum:MoveTo(myHRP.Position)
            local attempts = 0
            while attempts < 20 do
                local tHRP = getHRP(Hub.TargetPlayer)
                if tHRP and (myHRP.Position - tHRP.Position).Magnitude < 25 then break end
                tHum:MoveTo(myHRP.Position)
                task.wait(0.1)
                attempts += 1
            end
            notify("Target", Hub.TargetPlayer.Name .. " geholt")
        end
    end,
})

Tabs.Target:Button({
    Title = "Catch Player (Sofa-Methode)",
    Desc = "Faengt den Zielspieler mit einem Sofa und bringt ihn zu dir",
    Callback = function()
        if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
        local tHRP = getHRP(Hub.TargetPlayer)
        local myHRP = getHRP()
        if tHRP and myHRP and Remotes.Props then
            Remotes.Props:FireServer("Couch", tHRP.CFrame * CFrame.new(0, -1, 0))
            task.wait(0.3)
            Remotes.Props:FireServer("Couch", myHRP.CFrame * CFrame.new(0, 0, -4))
            notify("Target", Hub.TargetPlayer.Name .. " gefangen")
        end
    end,
})

Tabs.Target:Section({ Title = "Troll Features" })

Tabs.Target:Button({
    Title = "Bring By Couch",
    Callback = function()
        if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
        local tHRP = getHRP(Hub.TargetPlayer)
        local myHRP = getHRP()
        if tHRP and myHRP and Remotes.Props then
            Remotes.Props:FireServer("Couch", tHRP.CFrame * CFrame.new(0, -1, 0))
            task.wait(0.3)
            Remotes.Props:FireServer("Couch", myHRP.CFrame * CFrame.new(0, 0, -4))
            notify("Troll", Hub.TargetPlayer.Name .. " gebracht")
        end
    end,
})

Tabs.Target:Button({
    Title = "Kill / Void By Couch",
    Callback = function()
        if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
        local tHRP = getHRP(Hub.TargetPlayer)
        if tHRP and Remotes.Props then
            Remotes.Props:FireServer("Couch", tHRP.CFrame * CFrame.new(0, -1, 0))
            task.wait(0.3)
            Remotes.Props:FireServer("Couch", CFrame.new(0, -450, 0))
            notify("Troll", Hub.TargetPlayer.Name .. " ins Void")
        end
    end,
})

Tabs.Target:Button({
    Title = "Kill By Car",
    Callback = function()
        if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
        local tHRP = getHRP(Hub.TargetPlayer)
        local car, seat = getLocalCar()
        local root = car and (car.PrimaryPart or seat)
        if root and tHRP then
            root.CFrame = tHRP.CFrame * CFrame.new(0, 1, -2)
            root.AssemblyLinearVelocity = tHRP.CFrame.LookVector * 150
            notify("Troll", Hub.TargetPlayer.Name .. " gecrasht")
        else
            notify("Troll", "Erst in ein Auto setzen")
        end
    end,
})

Tabs.Target:Button({
    Title = "Fling Target Player",
    Callback = function()
        if not Hub.TargetPlayer then notify("Target", "Erst Ziel waehlen") return end
        task.spawn(function() skidFling(Hub.TargetPlayer) end)
        notify("Troll", Hub.TargetPlayer.Name .. " geflingt")
    end,
})

Tabs.Target:Section({ Title = "Chat Spam" })

local chatSpamText = "Brookhaven Hub by CoolStudios"
Tabs.Target:Input({
    Title = "Spam Nachricht",
    Placeholder = "Nachricht eingeben...",
    Value = "",
    Callback = function(val)
        if val and val ~= "" then
            chatSpamText = val
        end
    end,
})

Tabs.Target:Toggle({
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
                            local sayMsg = chatRemote:FindFirstChild("SayMessageRequest")
                            if sayMsg then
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

Tabs.Family:Section({ Title = "Family Controls" })

Tabs.Family:Button({
    Title = "Familie erstellen",
    Callback = function()
        if Remotes.BabyFollow then
            Remotes.BabyFollow:FireServer("CreateFamily")
            notify("Family", "Familie erstellt")
        end
    end,
})

Tabs.Family:Button({
    Title = "Alle zur Familie einladen",
    Callback = function()
        if Remotes.PlayerTrigger then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    Remotes.PlayerTrigger:FireServer("FamilyInvite", p)
                end
            end
            notify("Family", "Alle eingeladen")
        end
    end,
})

Tabs.Family:Section({ Title = "Baby Controls" })

Tabs.Family:Button({
    Title = "Baby Boy spawnen",
    Callback = function()
        if Remotes.BabyFollow then
            Remotes.BabyFollow:FireServer("SpawnChild", "Boy")
            if Hub.TargetPlayer then
                Remotes.BabyFollow:FireServer("CharacterFollowSpawnPlayer", Hub.TargetPlayer.Name)
            end
            notify("Baby", "Baby gespawnt")
        end
    end,
})

Tabs.Family:Button({
    Title = "Baby Boy respawnen",
    Callback = function()
        if Remotes.BabyFollow then
            Remotes.BabyFollow:FireServer("SpawnChild", "Boy")
            notify("Baby", "Baby respawnt")
        end
    end,
})

Tabs.Family:Button({
    Title = "Baby loeschen",
    Callback = function()
        if Remotes.BabyFollow then
            Remotes.BabyFollow:FireServer("DeleteFollowCharacter")
            notify("Baby", "Baby geloescht")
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
    if Remotes.PlayersHouse then
        pcall(function()
            Remotes.PlayersHouse:FireServer("UnBanPlayerFromHouse", LocalPlayer)
        end)
    end
    return total
end

Tabs.House:Section({ Title = "Auto Unban" })

Tabs.House:Button({
    Title = "Unban von allen Haeusern",
    Desc = "Entfernt dich von allen Haus-Bannlisten und loescht rote Bann-Barrieren",
    Callback = function()
        local n = unbanFromAllHouses()
        notify("Unban", string.format("%d Bann-Barrieren entfernt", n))
    end,
})

Tabs.House:Toggle({
    Title = "Auto Unban (Loop)",
    Desc = "Entfernt Bann-Barrieren automatisch alle 3 Sekunden",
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

Tabs.House:Section({ Title = "House Security (dein Haus)" })

Tabs.House:Button({
    Title = "Haus sperren (alle bannen)",
    Callback = function()
        if Remotes.PlayersHouse then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    Remotes.PlayersHouse:FireServer("BanPlayerFromHouse", p)
                end
            end
            notify("House", "Alle gebannt")
        end
    end,
})

Tabs.House:Button({
    Title = "Haus entsperren (alle entbannen)",
    Callback = function()
        if Remotes.PlayersHouse then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    Remotes.PlayersHouse:FireServer("UnBanPlayerFromHouse", p)
                end
            end
            notify("House", "Alle entbannt")
        end
    end,
})

Tabs.House:Toggle({
    Title = "Haus-Barrieren durchqueren",
    Desc = "Macht Barrieren in allen Haeusern durchgehbar",
    Value = false,
    Callback = function(state)
        Hub.Toggles.BypassBarriers = state
        if state then
            Hub.Connections.Bypass = RunService.Stepped:Connect(function()
                if not Hub.Toggles.BypassBarriers then return end
                local lots = getHouseLotsFolder()
                if lots then
                    for _, l in ipairs(lots:GetChildren()) do
                        for _, obj in ipairs(l:GetDescendants()) do
                            if obj:IsA("BasePart") and (obj.Name == "Barrier" or obj.Name:find("HouseBarrier") or obj.Name:find("BannedPlayers")) then
                                obj.CanCollide = false
                            end
                        end
                    end
                end
            end)
        else
            if Hub.Connections.Bypass then
                Hub.Connections.Bypass:Disconnect()
                Hub.Connections.Bypass = nil
            end
        end
    end,
})

Tabs.House:Section({ Title = "House Teleports" })

Tabs.House:Slider({
    Title = "Haus-Nummer",
    Step = 1,
    Value = { Min = 1, Max = 35, Default = 1 },
    Callback = function(val)
        Hub.SelectedHouseLot = val
    end,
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
                notify("House", "Zu Lot " .. Hub.SelectedHouseLot .. " (" .. lot.Name .. ")")
                return
            end
        end
        teleportTo(Vector3.new(-33 + (Hub.SelectedHouseLot * 15), 4, -30))
        notify("House", "Nahe Lot " .. Hub.SelectedHouseLot)
    end,
})

Tabs.House:Button({
    Title = "Loop Doorbell",
    Desc = "Klingelt dauerhaft an allen Haeusern in der Naehe",
    Value = false,
    Callback = nil,
})

local doorbellToggle = Tabs.House:Toggle({
    Title = "Loop Doorbell (Toggle)",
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

local houseText = ""
Tabs.House:Input({
    Title = "Haus-Schild Text",
    Placeholder = "Text fuer das Hausschild",
    Value = "",
    Callback = function(val)
        houseText = val
    end,
})

Tabs.House:Button({
    Title = "Haus-Schild setzen",
    Callback = function()
        if Remotes.RPHouseEvent then
            Remotes.RPHouseEvent:FireServer(houseText)
            notify("House", "Schild gesetzt")
        end
    end,
})

Tabs.Visuals:Section({ Title = "Player ESP" })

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
    Desc = "Macht Waende durchsichtig",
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
    Callback = function(val)
        Hub.SelectedFireColor = type(val) == "table" and val[1] or val
    end,
})

Tabs.Visuals:Toggle({
    Title = "Flame Aura",
    Value = false,
    Callback = function(state)
        Hub.Toggles.FireAura = state
        local hrp = getHRP()
        if not hrp then return end
        if state then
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
    Callback = function(val)
        Hub.OutfitTargetName = type(val) == "table" and val[1] or val
    end,
})

local function stealOutfit(targetName)
    local target = getPlayerByName(targetName)
    if not target then
        notify("Outfits", "Erst Spieler auswaehlen")
        return
    end
    local tChar = target.Character
    local myChar = LocalPlayer.Character
    if not tChar or not myChar then
        notify("Outfits", "Character nicht gefunden")
        return
    end
    local tHum = tChar:FindFirstChildOfClass("Humanoid")
    local myHum = myChar:FindFirstChildOfClass("Humanoid")
    if not tHum or not myHum then
        notify("Outfits", "Humanoid nicht gefunden")
        return
    end

    local ok = pcall(function()
        local desc = tHum:GetAppliedDescription()
        myHum:ApplyDescription(desc)
    end)

    if ok then
        task.wait(0.3)
        pcall(function()
            if Remotes.AvatarUpdate then
                Remotes.AvatarUpdate:FireServer(myHum:GetAppliedDescription())
            end
        end)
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
                copied = copied + 1
            end
        end
        for _, acc in ipairs(tChar:GetChildren()) do
            if acc:IsA("Accessory") then
                local existing = myChar:FindFirstChild(acc.Name)
                if existing then existing:Destroy() end
                local clone = acc:Clone()
                clone.Parent = myChar
                copied = copied + 1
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
            copied = copied + 1
        end
        if copied > 0 then
            notify("Outfits", "Outfit kopiert (" .. copied .. " Teile, lokal)")
        else
            notify("Outfits", "Outfit-Kopie fehlgeschlagen")
        end
    end
end

Tabs.Outfits:Button({
    Title = "Outfit stealen",
    Desc = "Kopiert das komplette Avatar-Outfit des Spielers",
    Callback = function()
        stealOutfit(Hub.OutfitTargetName)
    end,
})

Tabs.Outfits:Button({
    Title = "Ziel-Outfit stealen",
    Desc = "Stiehlt das Outfit vom Target-Tab-Spieler",
    Callback = function()
        if not Hub.TargetPlayer then notify("Outfits", "Erst Ziel im Target-Tab waehlen") return end
        stealOutfit(Hub.TargetPlayer.Name)
    end,
})

Tabs.Outfits:Section({ Title = "Special Effects" })

Tabs.Outfits:Button({
    Title = "Headless",
    Desc = "Entfernt den Kopf visuell",
    Callback = function()
        local hum = getHum()
        if not hum then return end
        local ok = pcall(function()
            local desc = hum:GetAppliedDescription()
            desc.Head = 0
            hum:ApplyDescription(desc)
        end)
        if ok then
            notify("Outfits", "Headless aktiviert (lokal)")
        else
            local head = getChar() and getChar():FindFirstChild("Head")
            if head then
                for _, face in ipairs(head:GetChildren()) do
                    if face:IsA("Decal") then face.Transparency = 1 end
                end
                head.Transparency = 1
                notify("Outfits", "Headless aktiviert")
            end
        end
    end,
})

Tabs.Outfits:Button({
    Title = "Korblox",
    Desc = "Gibt dir ein Korblox-Bein",
    Callback = function()
        local hum = getHum()
        if not hum then return end
        local ok = pcall(function()
            local desc = hum:GetAppliedDescription()
            desc.RightLeg = 90142905
            hum:ApplyDescription(desc)
        end)
        notify("Outfits", ok and "Korblox aktiviert (lokal)" or "Korblox fehlgeschlagen")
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
    Callback = function(val)
        customSoundId = val
    end,
})

Tabs.Music:Button({
    Title = "Musik abspielen",
    Callback = function()
        local id = tonumber(customSoundId)
        if not id then notify("Music", "Ungueltige Song ID") return end
        local hrp = getHRP()
        if not hrp then return end
        local sound = hrp:FindFirstChild("Hub_Music") or Instance.new("Sound")
        sound.Name = "Hub_Music"
        sound.SoundId = "rbxassetid://" .. id
        sound.Volume = 2
        sound.Looped = true
        sound.Parent = hrp
        sound:Play()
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

Tabs.Music:Section({ Title = "Haus-Radio" })

local houseSoundId = "1843559048"
Tabs.Music:Input({
    Title = "Haus-Radio Song ID",
    Placeholder = "Sound ID...",
    Value = "",
    Callback = function(val)
        houseSoundId = val
    end,
})

Tabs.Music:Button({
    Title = "Play Music To All (Haus-Radio)",
    Desc = "Spielt Musik ueber das Haus-Radio",
    Callback = function()
        local id = tonumber(houseSoundId)
        if not id then notify("Music", "Ungueltige Song ID") return end
        if Remotes.RPHouseEvent then
            pcall(function()
                Remotes.RPHouseEvent:FireServer("PlayingHouseMusic", "rbxassetid://" .. id)
            end)
        end
        notify("Music", "Haus-Radio spielt ID " .. id)
    end,
})

Tabs.Music:Section({ Title = "Track Library" })

for title, id in pairs(AUDIO_TRACKS) do
    Tabs.Music:Button({
        Title = "Play " .. title,
        Callback = function()
            local hrp = getHRP()
            if not hrp then return end
            local sound = hrp:FindFirstChild("Hub_Music") or Instance.new("Sound")
            sound.Name = "Hub_Music"
            sound.SoundId = "rbxassetid://" .. id
            sound.Volume = 2
            sound.Looped = true
            sound.Parent = hrp
            sound:Play()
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
        hoverSelected = type(value) == "table" and value[1] or value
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
    Desc = "Stellt die Uhrzeit auf Mittag",
    Callback = function()
        Lighting.ClockTime = 14
        notify("Welt", "Tag eingestellt")
    end,
})

Tabs.World:Button({
    Title = "Nacht",
    Desc = "Stellt die Uhrzeit auf Mitternacht",
    Callback = function()
        Lighting.ClockTime = 0
        notify("Welt", "Nacht eingestellt")
    end,
})

Tabs.World:Section({ Title = "Beleuchtung" })

Tabs.World:Button({
    Title = "Fullbright",
    Desc = "Maximale Helligkeit ueberall",
    Callback = function()
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        notify("Welt", "Fullbright aktiviert")
    end,
})

Tabs.World:Button({
    Title = "Remove Fog",
    Desc = "Entfernt den Nebel",
    Callback = function()
        Lighting.FogEnd = 1e6
        Lighting.FogStart = 1e6
        notify("Welt", "Nebel entfernt")
    end,
})

Tabs.Settings:Section({ Title = "Info" })

Tabs.Settings:Paragraph({
    Title = "Credits",
    Desc = "Brookhaven Hub v" .. Hub.Version .. "\nHover & Original: CoolStudios\nKill & Outfit Stealer: SP Hub / Ares Cloner\nUnban-Methode: NeverMedMs / Bingoo\nProtection: SP Hub Anti-Void/Anti-Fling",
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
        notify("Brookhaven Hub", "Alle Features gestoppt")
    end,
})

Tabs.Settings:Button({
    Title = "Unload",
    Desc = "Entfernt alle Verbindungen und schliesst das Menue",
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
        if hoverConn then pcall(function() hoverConn:Disconnect() end) end
        if viewConn then pcall(function() viewConn:Disconnect() end) end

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

LocalPlayer.CharacterRemoving:Connect(function()
    stopHover()
end)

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
    flingCooldown[player] = nil
    task.defer(function()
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

notify("Brookhaven Hub", "v" .. Hub.Version .. " geladen | by CoolStudios", 4)
