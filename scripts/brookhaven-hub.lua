local ZeroHub = {
    Version = "2.7.0",
    Title = "Brookhaven Hub",
    SubTitle = "BETA: REPORT BUGS IN DISCORD | brookhaven | Fly+Invis by CoolStudios/GeileMeilen",
    Connections = {},
    Toggles = {},
    ESPObjects = {},
    ActiveObjects = {},
    TargetPlayer = nil,
    SavedWalkSpeed = nil,
    SavedJumpPower = nil,
    SelectedMusic = 1843559048,
    SelectedProp = "Blocks",
    SelectedHouseLot = 1,
    SelectedFireColor = "White",
    SelectedDupeItem = "Equipped Tool",
    DupeAmount = 25,
    OrbitAngle = 0,
    OrbitRadius = 6,
    OrbitSpeed = 4,
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local UIS = UserInputService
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

local function loadRayfield()
    local cacheFiles = { "zerohub/rayfield_gen2.lua", "rayfield_gen2.lua" }
    if typeof and typeof(isfile) == "function" and typeof(readfile) == "function" then
        for _, path in ipairs(cacheFiles) do
            if isfile(path) then
                local ok, cached = pcall(readfile, path)
                if ok and type(cached) == "string" and #cached > 50000 then
                    local loadOk, lib = pcall(function() return loadstring(cached)() end)
                    if loadOk and lib and type(lib.CreateWindow) == "function" then
                        return lib
                    end
                end
            end
        end
    end

    local endpoints = {
        "https://github.com/SiriusSoftwareLtd/rayfield-gen2/releases/download/1.2.6/bundled.luau",
        "https://github.com/SiriusSoftwareLtd/rayfield-gen2/releases/latest/download/bundled.luau",
        "https://sirius.menu/gen2",
    }

    local req = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
        or (type(http) == "table" and type(http.request) == "function" and http.request)

    for _, url in ipairs(endpoints) do
        local src = nil
        local ok, res = pcall(function() return game:HttpGet(url) end)
        if ok and type(res) == "string" and #res > 50000 then
            src = res
        elseif req then
            local ok2, res2 = pcall(req, { Url = url, Method = "GET" })
            if ok2 and type(res2) == "table" and res2.StatusCode == 200 and type(res2.Body) == "string" and #res2.Body > 50000 then
                src = res2.Body
            end
        end

        if src then
            local loadOk, lib = pcall(function() return loadstring(src)() end)
            if loadOk and lib and type(lib.CreateWindow) == "function" then
                if type(writefile) == "function" then
                    task.spawn(function()
                        pcall(function()
                            if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("zerohub") then
                                makefolder("zerohub")
                            end
                            writefile("zerohub/rayfield_gen2.lua", src)
                        end)
                    end)
                end
                return lib
            end
        end
    end

    error("Failed to load Rayfield Gen2 from GitHub release mirrors and sirius.menu.", 0)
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
    pcall(function()
        if Window and Window.Notify and not Window.unloaded then
            Window:Notify({
                Title = title or "Brookhaven Hub",
                Content = content or "",
                Duration = duration or 2.5,
            })
        end
    end)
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
        if ZeroHub.SavedWalkSpeed then CurrentHum.WalkSpeed = ZeroHub.SavedWalkSpeed end
        if ZeroHub.SavedJumpPower then CurrentHum.JumpPower = ZeroHub.SavedJumpPower end
        if ZeroHub.Toggles.AntiSeat then CurrentHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end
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
        for i = 1, count do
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

task.spawn(function()
    pcall(function() loadstring(game:HttpGet("https://scriptblox.com/ingest/clientv2.lua"))("proj_fd59e5ccd219", "1.0.0", false) end)
end)

local function getZHubLogo()
    local path = "zerohub_logo.png"
    if type(isfile) == "function" and isfile(path) and type(getcustomasset) == "function" then
        local ok, asset = pcall(getcustomasset, path)
        if ok and asset then
            return asset
        end
    end
    if type(writefile) == "function" and type(isfile) == "function" and not isfile(path) then
        task.spawn(function()
            pcall(function()
                writefile(path, game:HttpGet("https://zerohub.cc/zhublogo.png"))
            end)
        end)
    end
    return "https://zerohub.cc/zhublogo.png"
end

Window = Rayfield:CreateWindow({
    Name = "Brookhaven Hub",
    Icon = getZHubLogo(),
    Subtitle = "BETA: REPORT BUGS IN DISCORD | brookhaven | Fly+Invis by CoolStudios/GeileMeilen",
    Theme = "Default",
})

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
        local ctrl = rawTab:CreateButton({
            Name = props.Title or props.Name or "Button",
            Description = props.Desc or props.Description,
            Callback = props.Callback,
        })
        return ctrl
    end

    function wrapped:Toggle(props)
        props = props or {}
        local defVal = false
        if props.Value ~= nil then
            defVal = props.Value
        elseif props.Default ~= nil then
            defVal = props.Default
        end
        local ctrl = rawTab:CreateToggle({
            Name = props.Title or props.Name or "Toggle",
            Description = props.Desc or props.Description,
            Value = defVal,
            Callback = props.Callback,
        })
        if ctrl and not ctrl.Set then
            function ctrl:Set(val, skipCallback)
                if typeof(val) ~= "boolean" then
                    val = not not val
                end
                self.value = val
                if self._animateIndicator then
                    pcall(function() self:_animateIndicator() end)
                end
                if not skipCallback and self.callback then
                    pcall(function() self.callback(self.value) end)
                end
                if self.window and self.window._persist then
                    pcall(function() self.window:_persist(self) end)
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
        local minVal = (props.Value and props.Value.Min) or (props.Range and props.Range[1]) or 0
        local maxVal = (props.Value and props.Value.Max) or (props.Range and props.Range[2]) or 100
        local defVal = (props.Value and props.Value.Default) or (props.Default ~= nil and props.Default) or (typeof(props.Value) == "number" and props.Value) or minVal
        local stepVal = props.Step or props.Increment or 1
        local ctrl = rawTab:CreateSlider({
            Name = props.Title or props.Name or "Slider",
            Description = props.Desc or props.Description,
            Range = { minVal, maxVal },
            Increment = stepVal,
            Value = defVal,
            Callback = props.Callback,
        })
        if ctrl and not ctrl.SetValue then
            ctrl.SetValue = ctrl.Set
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
        local ctrl = rawTab:CreateDropdown({
            Name = props.Title or props.Name or "Dropdown",
            Description = props.Desc or props.Description,
            Options = opts,
            Value = defVal,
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
        end
        return ctrl
    end

    function wrapped:Input(props)
        props = props or {}
        local ctrl = rawTab:CreateInput({
            Name = props.Title or props.Name or "Input",
            Placeholder = props.Placeholder or "",
            Numeric = props.Numeric or false,
            Value = props.Value or props.Default or "",
            Callback = props.Callback,
        })
        return ctrl
    end

    function wrapped:Section(props)
        props = props or {}
        return rawTab:CreateSection({
            Name = props.Title or props.Name or "Section",
        })
    end

    function wrapped:Paragraph(props)
        props = props or {}
        local ctrl = rawTab:CreateText({
            Name = props.Title or props.Name or "",
            Text = props.Desc or props.Text or "",
        })
        if ctrl then
            if not ctrl.SetDesc then
                ctrl.SetDesc = function(self, desc)
                    if self.Set then
                        pcall(function() self:Set(tostring(desc or "")) end)
                    end
                end
            end
            if not ctrl.SetTitle then
                ctrl.SetTitle = function(self, title)
                    if self.SetTitle then
                        pcall(function() self:SetTitle(tostring(title or "")) end)
                    end
                end
            end
        end
        return ctrl
    end

    function wrapped:Select()
        if rawTab.Select then
            pcall(function() rawTab:Select() end)
        end
    end

    setmetatable(wrapped, {
        __index = rawTab
    })

    return wrapped
end

local function createTab(props)
    local raw = Window:CreateTab({
        Name = props.Title or props.Name or "Tab",
        Icon = props.Icon or props.icon,
    })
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
    Hover = createTab({ Title = "Hover (CoolStudios)", Icon = "upload-cloud" }),
    FlyInvis = createTab({ Title = "Fly & Invis", Icon = "feather" }),
    Settings = createTab({ Title = "Settings", Icon = "settings" }),
}

local function selectDashboard()
    pcall(function()
        if Tabs.Dashboard and Tabs.Dashboard.Select then
            Tabs.Dashboard:Select()
        elseif Window and Window.Navigate then
            Window:Navigate("Dashboard")
        end
    end)
end
selectDashboard()

Tabs.Dashboard:Button({
    Title = "Copy Discord",
    Desc = "Copies invite link to clipboard",
    Callback = function()
        local clip = setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set)
        if clip then
            pcall(clip, "https://join.zerohub.cc/")
            notify("Discord", "Copied invite link to clipboard")
        else
            notify("Clipboard", "Clipboard function not supported")
        end
    end
})

Tabs.Dashboard:Section({ Title = "Server Info" })

local StatsCard = Tabs.Dashboard:Paragraph({
    Title = "Network & Server Status",
    Desc = "Loading ping and players..."
})

task.spawn(function()
    while task.wait(2.5) do
        if not Window or Window.Destroyed then break end
        local ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString():match("%d+") or 0)
        local fps = math.floor(Workspace:GetRealPhysicsFPS())
        local players = #Players:GetPlayers()
        StatsCard:SetDesc(string.format("Players: %d/32  |  Ping: %d ms  |  FPS: %d", players, ping, fps))
    end
end)

Tabs.Dashboard:Section({ Title = "Server Options" })

Tabs.Dashboard:Button({
    Title = "Rejoin Server",
    Desc = "Rejoins the same server",
    Callback = function()
        local TeleportService = game:GetService("TeleportService")
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end
})

Tabs.Hover:Section({ Title = "Hover & View by CoolStudios" })

local hoverHeight = 970
local hoverSelected = nil
local hovering = false
local autoView = false
local hoverConn = nil
local viewConn = nil
local wasAnchored = nil
local wasPlatformStand = nil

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
    if not hoverSelected then
        return
    end

    if viewConn then
        viewConn:Disconnect()
    end

    autoView = true

    viewConn = RunService.RenderStepped:Connect(function()
        if not autoView then
            return
        end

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
    if hovering then
        return
    end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if not hum or not root then
        return
    end

    hovering = true
    wasAnchored = root.Anchored
    wasPlatformStand = hum.PlatformStand

    hum.PlatformStand = true
    root.Anchored = true

    hoverConn = RunService.Heartbeat:Connect(function()
        if not hovering then
            return
        end

        local target = hoverSelected and Players:FindFirstChild(hoverSelected)
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

        if not target or not myRoot then
            return
        end

        local targetChar = target.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")

        if not targetRoot then
            return
        end

        local pos = targetRoot.Position + Vector3.new(0, hoverHeight, 0)

        myRoot.CFrame = CFrame.new(
            pos,
            pos + targetRoot.CFrame.LookVector
        )

        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

local HoverDropdown = Tabs.Hover:Dropdown({
    Title = "Spieler",
    Values = getPlayerList(),
    Callback = function(value)
        hoverSelected = value

        if autoView then
            startView()
        end
    end,
})

local function hoverRefresh()
    if hoverSelected and not Players:FindFirstChild(hoverSelected) then
        hoverSelected = nil
        stopHover()
        restoreCamera()
    end

    pcall(function()
        HoverDropdown:Set(getPlayerList())
    end)
end

Tabs.Hover:Slider({
    Title = "Höhe",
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
            if not hoverSelected then
                notify("Auto View", "Wähle zuerst einen Spieler aus.")
                return
            end

            startView()
        else
            restoreCamera()
        end
    end,
})

Tabs.Hover:Toggle({
    Title = "Über Spieler schweben",
    Value = false,
    Callback = function(value)
        if value then
            if not hoverSelected then
                notify("Hover", "Wähle zuerst einen Spieler aus.")
                return
            end

            startHover()
        else
            stopHover()
        end
    end,
})

Tabs.Hover:Button({
    Title = "Hover stoppen & Kamera zurücksetzen",
    Callback = function()
        stopHover()
        restoreCamera()
        notify("Hover", "Gestoppt")
    end,
})

Tabs.FlyInvis:Section({ Title = "Invisibility by GeileMeilen" })

_G.InvisibilityEnabled = false
_G.InvisibilityClone = nil

local ANIM_IDS = {
    idle = "rbxassetid://507766666",
    walk = "rbxassetid://507777826",
    jump = "rbxassetid://507765000",
    fall = "rbxassetid://507767968",
}

local invisState = nil
local invisBusy = false
local InvisToggle
local EspToggle

local function loadTrack(animator, id, looped)
    local anim = Instance.new("Animation")
    anim.AnimationId = id
    local track = animator:LoadAnimation(anim)
    track.Priority = Enum.AnimationPriority.Action
    track.Looped = looped
    return track
end

local function attachTool(tool)
    if not invisState or not invisState.clone.Parent then return end
    local handle = tool:FindFirstChild("Handle")
    local hand = invisState.clone:FindFirstChild("RightHand") or invisState.clone:FindFirstChild("Right Arm")
    if not handle or not hand then return end

    for _, obj in ipairs(handle:GetChildren()) do
        if obj:IsA("Weld") or obj:IsA("WeldConstraint") then
            obj:Destroy()
        end
    end
    tool.Parent = invisState.clone

    local weld = Instance.new("Weld")
    weld.Name = "CloneToolWeld"
    weld.Part0 = hand
    weld.Part1 = handle
    weld.C0 = CFrame.new(0, -1, 0)
    weld.Parent = handle
    invisState.tool = tool
end

local function releaseTool(char)
    local tool = invisState and invisState.tool
    if not tool then return end
    local handle = tool:FindFirstChild("Handle")
    if handle then
        local weld = handle:FindFirstChild("CloneToolWeld")
        if weld then weld:Destroy() end
    end
    if char and char.Parent and tool.Parent then
        tool.Parent = char
    end
    invisState.tool = nil
end

local function invisCleanup(restoreCharacter)
    local s = invisState
    if not s then return end
    invisState = nil

    for _, c in ipairs(s.connections) do
        c:Disconnect()
    end

    local char, hum, root = s.char, s.hum, s.root
    local cloneRoot = s.clone and s.clone:FindFirstChild("HumanoidRootPart")
    local target = cloneRoot and cloneRoot.CFrame

    invisState = s
    releaseTool(char)
    invisState = nil

    for _, track in pairs(s.tracks) do
        track:Stop(0)
    end

    _G.InvisibilityEnabled = false
    _G.InvisibilityClone = nil
    if s.clone then s.clone:Destroy() end

    if restoreCharacter and char and char.Parent and hum and hum.Parent and root and root.Parent then
        root.Anchored = false
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if target then root.CFrame = target end

        for inst, props in pairs(s.saved) do
            if inst.Parent then
                for name, value in pairs(props) do
                    inst[name] = value
                end
            end
        end

        hum.PlatformStand = false
        hum.Sit = false
        hum.WalkSpeed = s.walkSpeed
        hum.JumpPower = s.jumpPower
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        hum.HipHeight = s.hipHeight
        task.delay(0.05, function()
            if hum.Parent then hum.HipHeight = s.hipHeight end
        end)
        task.delay(0.2, function()
            if hum.Parent then hum.HipHeight = s.hipHeight end
        end)

        workspace.CurrentCamera.CameraSubject = hum
    end
end

local function invisEnable()
    if invisState then return false end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return false end

    local startCFrame = root.CFrame

    local wasArchivable = char.Archivable
    char.Archivable = true
    local clone = char:Clone()
    char.Archivable = wasArchivable

    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("LuaSourceContainer") or d:IsA("Tool") or d:IsA("BodyMover") then
            d:Destroy()
        end
    end
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Transparency = (d.Name == "HumanoidRootPart") and 1 or 0.5
            d.CanCollide = true
            d.Anchored = false
        elseif d:IsA("Decal") then
            d.Transparency = 0.5
        end
    end

    local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
    local cloneHum = clone:FindFirstChildOfClass("Humanoid")
    if not cloneRoot or not cloneHum then
        clone:Destroy()
        return false
    end

    cloneHum.PlatformStand = false
    cloneHum.AutoRotate = true
    clone.Parent = workspace
    cloneRoot.CFrame = startCFrame
    cloneRoot.AssemblyLinearVelocity = Vector3.zero
    cloneHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

    local animator = cloneHum:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = cloneHum
    end

    local tracks = {
        idle = loadTrack(animator, ANIM_IDS.idle, true),
        walk = loadTrack(animator, ANIM_IDS.walk, true),
        jump = loadTrack(animator, ANIM_IDS.jump, false),
        fall = loadTrack(animator, ANIM_IDS.fall, true),
    }

    invisState = {
        char = char,
        hum = hum,
        root = root,
        clone = clone,
        cloneHum = cloneHum,
        tracks = tracks,
        connections = {},
        saved = {},
        walkSpeed = hum.WalkSpeed,
        jumpPower = hum.JumpPower,
        hipHeight = hum.HipHeight,
        current = nil,
    }

    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            invisState.saved[d] = { Transparency = d.Transparency, CanCollide = d.CanCollide }
            d.Transparency = 1
            d.CanCollide = false
        elseif d:IsA("Decal") then
            invisState.saved[d] = { Transparency = d.Transparency }
            d.Transparency = 1
        end
    end

    local hiddenPosition = startCFrame.Position + Vector3.new(0, -500, 0)
    local hiddenCFrame = CFrame.new(hiddenPosition) * CFrame.Angles(math.pi, 0, 0)
    invisState.hiddenCFrame = hiddenCFrame
    root.CFrame = hiddenCFrame
    root.AssemblyLinearVelocity = Vector3.zero
    hum.PlatformStand = true
    hum.WalkSpeed = 0
    hum.JumpPower = 0

    table.insert(invisState.connections, RunService.Heartbeat:Connect(function()
        if not invisState or invisState.root ~= root or not root.Parent then return end
        if root.CFrame.Position ~= invisState.hiddenCFrame.Position or root.AssemblyLinearVelocity.Magnitude > 0.01 then
            root.CFrame = invisState.hiddenCFrame
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end))

    workspace.CurrentCamera.CameraSubject = cloneHum

    _G.InvisibilityClone = clone
    _G.InvisibilityEnabled = true

    local tool = char:FindFirstChildOfClass("Tool")
    if tool then attachTool(tool) end

    table.insert(invisState.connections, char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            task.defer(attachTool, child)
        end
    end))

    table.insert(invisState.connections, hum.Died:Connect(function()
        invisCleanup(false)
        if InvisToggle then
            invisBusy = true
            InvisToggle:Set(false)
            invisBusy = false
        end
    end))

    table.insert(invisState.connections, RunService.RenderStepped:Connect(function()
        local s = invisState
        if not s then return end

        if not s.clone.Parent or s.cloneHum.Health <= 0 then
            invisCleanup(true)
            return
        end

        local flying = _G.CoolStudioFlying == true

        if not flying then
            s.cloneHum:Move(s.hum.MoveDirection, false)
            s.cloneHum.Jump = UIS:IsKeyDown(Enum.KeyCode.Space) or s.hum.Jump
        end

        local want = "idle"
        local floor = s.cloneHum.FloorMaterial
        if flying then
            want = "idle"
        elseif floor == Enum.Material.Air then
            want = (s.clone.HumanoidRootPart.AssemblyLinearVelocity.Y > 1) and "jump" or "fall"
        elseif s.cloneHum.MoveDirection.Magnitude > 0.1 then
            want = "walk"
        end

        if want ~= s.current then
            if s.current then s.tracks[s.current]:Stop(0.1) end
            s.tracks[want]:Play(0.1)
            s.current = want
        end
    end))

    return true
end

local function invisDisable()
    invisCleanup(true)
end

InvisToggle = Tabs.FlyInvis:Toggle({
    Title = "Invisibility",
    Value = false,
    Callback = function(value)
        if invisBusy then return end
        if value then
            if not invisEnable() then
                invisBusy = true
                InvisToggle:Set(false)
                invisBusy = false
            end
        else
            invisDisable()
        end
    end,
})

Tabs.FlyInvis:Section({ Title = "Invis ESP by GeileMeilen" })

local esp = {
    enabled = false,
    normalColor = Color3.fromRGB(180, 0, 255),
    invisColor = Color3.fromRGB(255, 170, 0),
    objects = {},
    folder = nil,
    conn = nil,
}

local function isInvisUser(root)
    return root.CFrame.UpVector.Y < -0.95
end

local function createEsp(plr)
    local ghost = Instance.new("Part")
    ghost.Name = "Ghost_" .. plr.Name
    ghost.Anchored = true
    ghost.CanCollide = false
    ghost.CanQuery = false
    ghost.CanTouch = false
    ghost.Transparency = 1
    ghost.Size = Vector3.new(4, 5, 2)
    ghost.Parent = esp.folder

    local highlight = Instance.new("Highlight")
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.7
    highlight.OutlineTransparency = 0
    highlight.Enabled = false
    highlight.Parent = esp.folder

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 200, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = false
    billboard.Parent = esp.folder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextStrokeTransparency = 0
    label.Parent = billboard

    local obj = { ghost = ghost, highlight = highlight, billboard = billboard, label = label }
    esp.objects[plr] = obj
    return obj
end

local function hideEsp(obj)
    obj.highlight.Enabled = false
    obj.billboard.Enabled = false
    obj.highlight.Adornee = nil
    obj.billboard.Adornee = nil
end

local function removeEsp(plr)
    local obj = esp.objects[plr]
    if not obj then return end
    esp.objects[plr] = nil
    obj.ghost:Destroy()
    obj.highlight:Destroy()
    obj.billboard:Destroy()
end

local function updateEsp()
    local cam = workspace.CurrentCamera
    if not cam then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local obj = esp.objects[plr] or createEsp(plr)
            local char = plr.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")

            if not root then
                hideEsp(obj)
            else
                local invis = isInvisUser(root)
                local color = invis and esp.invisColor or esp.normalColor
                local pos

                if invis then
                    pos = root.Position + Vector3.new(0, 80, 0)
                    obj.ghost.CFrame = CFrame.new(pos)
                    obj.highlight.Adornee = obj.ghost
                    obj.billboard.Adornee = obj.ghost
                else
                    pos = root.Position
                    obj.highlight.Adornee = char
                    obj.billboard.Adornee = char:FindFirstChild("Head") or root
                end

                obj.highlight.FillColor = color
                obj.highlight.OutlineColor = color
                obj.label.TextColor3 = color
                obj.label.Text = (invis and "[INVIS] " or "") .. plr.Name .. "\n" .. math.floor((cam.CFrame.Position - pos).Magnitude) .. " studs"
                obj.highlight.Enabled = true
                obj.billboard.Enabled = true
            end
        end
    end
end

local function setEsp(on)
    if on == esp.enabled then return end
    esp.enabled = on

    if on then
        esp.folder = Instance.new("Folder")
        esp.folder.Name = "CoolStudiosESP"
        esp.folder.Parent = workspace
        esp.conn = RunService.RenderStepped:Connect(updateEsp)
    else
        if esp.conn then
            esp.conn:Disconnect()
            esp.conn = nil
        end
        for plr in pairs(esp.objects) do
            removeEsp(plr)
        end
        if esp.folder then
            esp.folder:Destroy()
            esp.folder = nil
        end
    end
end

local espPlayerRemovingConn = Players.PlayerRemoving:Connect(removeEsp)

EspToggle = Tabs.FlyInvis:Toggle({
    Title = "ESP (Namen & Invis-Erkennung)",
    Value = false,
    Callback = function(value)
        setEsp(value)
    end,
})

Tabs.FlyInvis:Section({ Title = "Fly by CoolStudios" })

local MIN_SPEED, MAX_SPEED = 10, 2000
local flySpeed = 408
local flying = false
local allowSit = true
local autoJump = true

local bodyVelocity, bodyGyro, flyConn, stateConn
local flyHum, flyRoot

_G.CoolStudioFlying = false

local function invisActive()
    local clone = _G.InvisibilityClone
    return _G.InvisibilityEnabled == true or (clone ~= nil and clone.Parent ~= nil)
end

local function getFlyParts()
    local char = LocalPlayer.Character
    local clone = _G.InvisibilityClone
    if invisActive() and clone and clone.Parent then
        char = clone
    end
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    return char, hum, root
end

local function setFlyStates(hum, enabled)
    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled)
    hum:SetStateEnabled(Enum.HumanoidStateType.Landed, enabled)
    hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, enabled)
    hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, enabled)
    if not allowSit then
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, enabled)
    end
end

local function detachFly()
    if stateConn then stateConn:Disconnect() stateConn = nil end
    if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end

    local hum = flyHum
    flyHum, flyRoot = nil, nil
    if hum and hum.Parent then
        if not (invisActive() and hum.Parent == LocalPlayer.Character) then
            hum.PlatformStand = false
        end
        hum.AutoRotate = true
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Landed, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
    end
    return hum
end

local function attachFly(hum, root)
    flyHum, flyRoot = hum, root
    hum.PlatformStand = true
    hum.AutoRotate = false
    setFlyStates(hum, false)

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Name = "FlyVelocity"
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = root

    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.Name = "FlyGyro"
    bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bodyGyro.P = 10000
    bodyGyro.D = 500
    bodyGyro.CFrame = root.CFrame
    bodyGyro.Parent = root

    stateConn = hum.StateChanged:Connect(function(_, new)
        if flying and new == Enum.HumanoidStateType.Seated and not allowSit then
            hum.Sit = false
        end
    end)
end

local function stopFly(silent)
    if not flying then return end
    flying = false
    _G.CoolStudioFlying = false
    if flyConn then flyConn:Disconnect() flyConn = nil end

    local hum = detachFly()
    if hum and hum.Parent and autoJump then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
    if not silent then
        notify("Fly", "Aus")
    end
end

local function startFly()
    if flying then return end
    local _, hum, root = getFlyParts()
    if not hum or not root then
        notify("Fly", "Kein Character gefunden")
        return
    end

    flying = true
    _G.CoolStudioFlying = true
    attachFly(hum, root)

    flyConn = RunService.RenderStepped:Connect(function()
        if not flying then return end

        local _, targetHum, targetRoot = getFlyParts()
        if targetHum and targetRoot and targetRoot ~= flyRoot then
            detachFly()
            attachFly(targetHum, targetRoot)
        end

        if not bodyVelocity or not bodyGyro or not flyRoot or not flyRoot.Parent then
            stopFly(true)
            return
        end

        local cam = workspace.CurrentCamera
        local dir = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end

        if dir.Magnitude > 0 then
            bodyVelocity.Velocity = dir.Unit * flySpeed
        else
            bodyVelocity.Velocity = Vector3.zero
        end
        bodyGyro.CFrame = cam.CFrame
    end)

    notify("Fly", "An - WASD + Space/Ctrl")
end

local FlyToggle = Tabs.FlyInvis:Toggle({
    Title = "Fly (Taste F)",
    Value = false,
    Callback = function(value)
        if value then
            startFly()
        else
            stopFly()
        end
    end,
})

Tabs.FlyInvis:Slider({
    Title = "FlySpeed",
    Range = { MIN_SPEED, MAX_SPEED },
    Increment = 5,
    Value = flySpeed,
    Callback = function(value)
        flySpeed = value
    end,
})

Tabs.FlyInvis:Toggle({
    Title = "Sitzen erlauben",
    Value = allowSit,
    Callback = function(value)
        allowSit = value
        if flyHum and flyHum.Parent then
            flyHum:SetStateEnabled(Enum.HumanoidStateType.Seated, allowSit)
        end
    end,
})

Tabs.FlyInvis:Toggle({
    Title = "Auto-Jump",
    Value = autoJump,
    Callback = function(value)
        autoJump = value
    end,
})

local flyKeyConn = UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.F then
        if flying then
            stopFly()
            pcall(function() FlyToggle:Set(false) end)
        else
            startFly()
            pcall(function() FlyToggle:Set(true) end)
        end
    elseif input.KeyCode == Enum.KeyCode.X then
        invisBusy = true
        if invisState then
            invisDisable()
            pcall(function() InvisToggle:Set(false) end)
        else
            if invisEnable() then
                pcall(function() InvisToggle:Set(true) end)
            end
        end
        invisBusy = false
    end
end)

local flyCharAddedConn = LocalPlayer.CharacterAdded:Connect(function()
    if flying then
        flying = false
        _G.CoolStudioFlying = false
        if flyConn then flyConn:Disconnect() flyConn = nil end
        detachFly()
        pcall(function() FlyToggle:Set(false) end)
    end
    invisCleanup(false)
    pcall(function() InvisToggle:Set(false) end)
end)

local flyCharRemovingConn = LocalPlayer.CharacterRemoving:Connect(function()
    invisCleanup(false)
    pcall(function() InvisToggle:Set(false) end)
end)

local antiAfkConn = LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end)

local playerAddedConn = Players.PlayerAdded:Connect(hoverRefresh)

local playerRemovingConn = Players.PlayerRemoving:Connect(function(player)
    if hoverSelected == player.Name then
        hoverSelected = nil
        stopHover()
        restoreCamera()
    end

    task.defer(hoverRefresh)
end)

local addedConn = LocalPlayer.CharacterAdded:Connect(function(character)
    stopHover()

    if autoView then
        task.wait(0.5)
        startView()
    end
end)

table.insert(ZeroHub.Connections, antiAfkConn)
table.insert(ZeroHub.Connections, playerAddedConn)
table.insert(ZeroHub.Connections, playerRemovingConn)
table.insert(ZeroHub.Connections, addedConn)
table.insert(ZeroHub.Connections, flyKeyConn)
table.insert(ZeroHub.Connections, flyCharAddedConn)
table.insert(ZeroHub.Connections, flyCharRemovingConn)
table.insert(ZeroHub.Connections, espPlayerRemovingConn)

Tabs.Settings:Button({
    Title = "Unload",
    Desc = "Brookhaven Hub entladen (Fly: CoolStudios | Invis: GeileMeilen)",
    Callback = function()
        stopHover()
        restoreCamera()
        stopFly(true)
        invisCleanup(true)
        setEsp(false)

        for _, conn in ipairs(ZeroHub.Connections) do
            pcall(function() conn:Disconnect() end)
        end
        table.clear(ZeroHub.Connections)

        _G.InvisibilityEnabled = nil
        _G.InvisibilityClone = nil
        _G.CoolStudioFlying = nil

        pcall(function()
            Window:Unload()
        end)
    end
})

notify("Brookhaven Hub", "v" .. ZeroHub.Version .. " geladen by CoolStudios", 4)