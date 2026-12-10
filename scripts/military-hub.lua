local ok, err = pcall(function()
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end

    repeat
        task.wait()
    until game.Players.LocalPlayer

    local Services = {
        Players = game:GetService("Players"),
        RunService = game:GetService("RunService"),
        UserInputService = game:GetService("UserInputService"),
        TeleportService = game:GetService("TeleportService"),
        Lighting = game:GetService("Lighting"),
        VirtualUser = game:GetService("VirtualUser"),
        GuiService = game:GetService("GuiService"),
        HttpService = game:GetService("HttpService"),
        StarterGui = game:GetService("StarterGui"),
    }

    local LocalPlayer = Services.Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

    local Window = Rayfield:CreateWindow({
        name = "Military Hub",
        subtitle = "by CoolStudios",
        theme = "amethyst",
        sidebarLayout = true,
        configuration = {
            autoSave = true,
            autoLoad = true,
        },
    })

    task.wait(0.5)

    local Defaults = {
        esp = {
            enabled = false,
            showName = true,
            showHealth = true,
            showDistance = true,
            showSpeed = true,
            showOutline = true,
            showFill = true,
            color = Color3.fromRGB(255, 0, 0),
            friendColor = Color3.fromRGB(0, 255, 120),
        },
        aim = {
            enabled = false,
            fov = 120,
            wallCheck = true,
            smoothness = 1,
        },
        movement = {
            walkSpeed = 16,
            jumpPower = 50,
            noclip = false,
            infiniteJump = false,
        },
        cash = {
            enabled = false,
            delay = 1,
        },
        visuals = {
            fullbright = false,
            noFog = false,
            fpsBoost = false,
            removeGrass = false,
            cameraFov = 70,
        },
        misc = {
            antiAfk = false,
            autoPrompt = false,
            autoRejoin = false,
            clickTp = false,
        },
        keys = {
            noclip = Enum.KeyCode.N,
            clickTp = Enum.KeyCode.T,
            menu = Enum.KeyCode.RightShift,
        },
    }

    local function deepCopy(source)
        local copy = {}
        for key, value in pairs(source) do
            if type(value) == "table" then
                copy[key] = deepCopy(value)
            else
                copy[key] = value
            end
        end
        return copy
    end

    local Settings = deepCopy(Defaults)
    local UiState = {
        running = true,
        targetPlayer = nil,
        spectating = false,
        oldFov = Camera.FieldOfView,
        oldCharacterSize = nil,
    }
    local Friends = {}
    local Connections = {}

    local function addConnection(signal, handler)
        local connection = signal:Connect(handler)
        table.insert(Connections, connection)
        return connection
    end

    local function notify(title, content)
        pcall(function()
            Window:Notify({
                title = title,
                content = content,
                duration = 3,
            })
        end)
    end

    local CharacterController = {}

    function CharacterController.getCharacter()
        return LocalPlayer.Character
    end

    function CharacterController.getRoot()
        local character = LocalPlayer.Character
        return character and character:FindFirstChild("HumanoidRootPart")
    end

    function CharacterController.getHumanoid()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health > 0 then
            return humanoid
        end
        return nil
    end

    function CharacterController.applyMovement()
        local humanoid = CharacterController.getHumanoid()
        if not humanoid then
            return
        end
        humanoid.WalkSpeed = Settings.movement.walkSpeed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Settings.movement.jumpPower
    end

    local function isFriend(player)
        return Friends[player.Name] == true
    end

    local function getOtherPlayerNames()
        local names = {}
        for _, player in ipairs(Services.Players:GetPlayers()) do
            if player ~= LocalPlayer then
                table.insert(names, player.Name)
            end
        end
        table.sort(names)
        return names
    end

    local function hasLineOfSight(player)
        if not Settings.aim.wallCheck then
            return true
        end
        local root = CharacterController.getRoot()
        local head = player.Character and player.Character:FindFirstChild("Head")
        if not root or not head then
            return false
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character, player.Character }
        return workspace:Raycast(root.Position, head.Position - root.Position, params) == nil
    end

    local AimController = {}

    function AimController.findTarget()
        local mouse = Services.UserInputService:GetMouseLocation()
        local bestPlayer = nil
        local bestDistance = Settings.aim.fov

        for _, player in ipairs(Services.Players:GetPlayers()) do
            if player ~= LocalPlayer and not isFriend(player) and player.Character then
                local head = player.Character:FindFirstChild("Head")
                local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                if head and humanoid and humanoid.Health > 0 and hasLineOfSight(player) then
                    local screenPosition, onScreen = Camera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local distance = (Vector2.new(screenPosition.X, screenPosition.Y) - mouse).Magnitude
                        if distance < bestDistance then
                            bestPlayer = player
                            bestDistance = distance
                        end
                    end
                end
            end
        end

        return bestPlayer
    end

    function AimController.isHoldingAim()
        return Services.UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    end

    function AimController.focus(target)
        local head = target and target.Character and target.Character:FindFirstChild("Head")
        if not head then
            return
        end
        local desired = CFrame.new(Camera.CFrame.Position, head.Position)
        local alpha = 1 / math.max(Settings.aim.smoothness, 1)
        Camera.CFrame = Camera.CFrame:Lerp(desired, alpha)
    end

    local EspController = {}
    EspController.objects = {}

    function EspController.create(player)
        local character = player.Character
        local head = character and character:FindFirstChild("Head")
        if not head then
            return
        end

        local highlight = Instance.new("Highlight")
        highlight.FillColor = Settings.esp.color
        highlight.OutlineColor = Settings.esp.color
        highlight.FillTransparency = Settings.esp.showFill and 0.6 or 1
        highlight.OutlineTransparency = Settings.esp.showOutline and 0 or 1
        highlight.Parent = character

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "MilitaryHubEsp"
        billboard.Size = UDim2.new(0, 160, 0, 72)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = head

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeTransparency = 0.35
        label.Font = Enum.Font.GothamSemibold
        label.TextSize = 13
        label.Text = ""
        label.Parent = billboard

        EspController.objects[player] = {
            character = character,
            highlight = highlight,
            billboard = billboard,
            label = label,
        }
    end

    function EspController.remove(player)
        local entry = EspController.objects[player]
        if not entry then
            return
        end
        if entry.highlight then
            entry.highlight:Destroy()
        end
        if entry.billboard then
            entry.billboard:Destroy()
        end
        EspController.objects[player] = nil
    end

    function EspController.clear()
        for player in pairs(EspController.objects) do
            EspController.remove(player)
        end
    end

    function EspController.refresh(player)
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        local head = character and character:FindFirstChild("Head")

        if not (character and humanoid and rootPart and head and humanoid.Health > 0) then
            EspController.remove(player)
            return
        end

        local entry = EspController.objects[player]
        if not entry or entry.character ~= character then
            EspController.remove(player)
            EspController.create(player)
            entry = EspController.objects[player]
        end
        if not entry then
            return
        end

        local friend = isFriend(player)
        local color = friend and Settings.esp.friendColor or Settings.esp.color
        local localRoot = CharacterController.getRoot()
        local lines = {}

        if Settings.esp.showName then
            table.insert(lines, player.DisplayName .. (friend and " [F]" or ""))
        end
        if Settings.esp.showHealth then
            table.insert(lines, string.format("HP %d", math.floor(humanoid.Health)))
        end
        if Settings.esp.showDistance and localRoot then
            table.insert(lines, string.format("%dm", math.floor((rootPart.Position - localRoot.Position).Magnitude)))
        end
        if Settings.esp.showSpeed then
            table.insert(lines, string.format("%d spd", math.floor(rootPart.AssemblyLinearVelocity.Magnitude)))
        end

        entry.label.Text = table.concat(lines, "\n")
        entry.highlight.FillColor = color
        entry.highlight.OutlineColor = color
        entry.highlight.FillTransparency = Settings.esp.showFill and 0.6 or 1
        entry.highlight.OutlineTransparency = Settings.esp.showOutline and 0 or 1
    end

    function EspController.update()
        if not Settings.esp.enabled then
            EspController.clear()
            return
        end
        for _, player in ipairs(Services.Players:GetPlayers()) do
            if player ~= LocalPlayer then
                EspController.refresh(player)
            end
        end
        for player in pairs(EspController.objects) do
            if not player.Parent then
                EspController.remove(player)
            end
        end
    end

    local CashController = {}
    CashController.collecting = false

    function CashController.findPads()
        local pads = {}
        local plots = workspace:FindFirstChild("Plots")
        if not plots then
            return pads
        end
        for _, descendant in ipairs(plots:GetDescendants()) do
            if descendant.Name == "CollectPad"
                and descendant:IsA("BasePart")
                and descendant:FindFirstChildWhichIsA("TouchTransmitter", true)
            then
                table.insert(pads, descendant)
            end
        end
        return pads
    end

    function CashController.findClosestPad()
        local pads = CashController.findPads()
        local root = CharacterController.getRoot()
        if #pads == 0 or not root then
            return nil
        end
        local origin = root.Position
        table.sort(pads, function(a, b)
            return (a.Position - origin).Magnitude < (b.Position - origin).Magnitude
        end)
        return pads[1]
    end

    function CashController.collect()
        if CashController.collecting then
            return
        end

        local character = CharacterController.getCharacter()
        local root = CharacterController.getRoot()
        if not character or not root or not CharacterController.getHumanoid() then
            return
        end

        local pad = CashController.findClosestPad()
        if not pad then
            notify("Cash", "Kein CollectPad gefunden")
            return
        end

        CashController.collecting = true
        local returnCFrame = root.CFrame

        local saved = {}
        for _, descendant in ipairs(character:GetDescendants()) do
            if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
                saved[descendant] = descendant.Transparency
                descendant.Transparency = 1
            end
        end

        root.CFrame = pad.CFrame + Vector3.new(0, 2, 0)
        task.wait(0.4)

        for _ = 1, 3 do
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    pcall(function()
                        firetouchinterest(part, pad, 0)
                        firetouchinterest(part, pad, 1)
                    end)
                end
            end
            task.wait(0.15)
        end

        local prompt = pad:FindFirstChildOfClass("ProximityPrompt")
            or (pad.Parent and pad.Parent:FindFirstChildOfClass("ProximityPrompt"))
        if prompt then
            pcall(function()
                fireproximityprompt(prompt)
            end)
        end

        task.wait(0.3)
        root.CFrame = returnCFrame
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero

        for object, transparency in pairs(saved) do
            if object and object.Parent then
                object.Transparency = transparency
            end
        end

        CashController.collecting = false
    end

    local VisualsController = {}
    VisualsController.snapshot = nil
    VisualsController.hiddenParts = {}

    function VisualsController.capture()
        if VisualsController.snapshot then
            return
        end
        VisualsController.snapshot = {
            Brightness = Services.Lighting.Brightness,
            ClockTime = Services.Lighting.ClockTime,
            Ambient = Services.Lighting.Ambient,
            OutdoorAmbient = Services.Lighting.OutdoorAmbient,
            GlobalShadows = Services.Lighting.GlobalShadows,
            FogStart = Services.Lighting.FogStart,
            FogEnd = Services.Lighting.FogEnd,
        }
    end

    function VisualsController.restore()
        local snapshot = VisualsController.snapshot
        if not snapshot then
            return
        end
        for key, value in pairs(snapshot) do
            Services.Lighting[key] = value
        end
        VisualsController.snapshot = nil
    end

    function VisualsController.applyLighting()
        local fullbright = Settings.visuals.fullbright
        local noFog = Settings.visuals.noFog

        if not fullbright and not noFog then
            VisualsController.restore()
        else
            VisualsController.capture()
            if fullbright then
                Services.Lighting.Brightness = 3
                Services.Lighting.ClockTime = 14
                Services.Lighting.Ambient = Color3.fromRGB(185, 185, 185)
                Services.Lighting.OutdoorAmbient = Color3.fromRGB(185, 185, 185)
                Services.Lighting.GlobalShadows = false
            end
            if noFog then
                Services.Lighting.FogStart = 100000
                Services.Lighting.FogEnd = 100000
            end
        end

        Camera.FieldOfView = Settings.visuals.cameraFov
    end

    function VisualsController.setFpsBoost(state)
        if state then
            Services.Lighting.GlobalShadows = false
            Services.Lighting.Brightness = 1
            for _, descendant in ipairs(workspace:GetDescendants()) do
                if descendant:IsA("BasePart") and (descendant.Material == Enum.Material.Neon or descendant.Material == Enum.Material.Glass) then
                    descendant.Material = Enum.Material.SmoothPlastic
                end
                if descendant:IsA("ParticleEmitter") or descendant:IsA("Smoke") or descendant:IsA("Fire") or descendant:IsA("Sparkles") then
                    descendant.Enabled = false
                    table.insert(VisualsController.hiddenParts, descendant)
                end
                if descendant:IsA("Texture") or descendant:IsA("Decal") then
                    descendant.Transparency = 1
                    table.insert(VisualsController.hiddenParts, descendant)
                end
            end
            pcall(function()
                Services.StarterGui:SetCore("SendNotification", {
                    Title = "Military Hub",
                    Text = "FPS Boost aktiv",
                    Duration = 2,
                })
            end)
        else
            for _, object in ipairs(VisualsController.hiddenParts) do
                pcall(function()
                    if object and object.Parent then
                        if object:IsA("Texture") or object:IsA("Decal") then
                            object.Transparency = 0
                        else
                            object.Enabled = true
                        end
                    end
                end)
            end
            VisualsController.hiddenParts = {}
        end
    end

    function VisualsController.setRemoveGrass(state)
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.Decoration = not state
        end
    end

    local ServerController = {}

    function ServerController.getServerPlayers()
        return #Services.Players:GetPlayers()
    end

    function ServerController.rejoin()
        Services.TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end

    function ServerController.serverHop()
        pcall(function()
            Services.TeleportService:Teleport(game.PlaceId, LocalPlayer, {
                avoidServers = (Services.HttpService and Services.HttpService:JSONDecode(game:HttpGet("https://gamejoin.roblox.com/v1/join-with-place-id", true) ~= nil) and nil) or nil,
            })
        end)
        Services.TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end

    function ServerController.enableAutoRejoin()
        addConnection(LocalPlayer:WaitForChild("OnTeleport"):Connect(function(state)
            if state == Enum.TeleportState.Failed and Settings.misc.autoRejoin then
                task.wait(2)
                ServerController.rejoin()
            end
        end))
        Services.GuiService.ErrorMessageChanged:Connect(function(message)
            if Settings.misc.autoRejoin and message and message ~= "" then
                task.wait(2)
                ServerController.rejoin()
            end
        end)
    end

    local SpectateController = {}
    SpectateController.target = nil

    function SpectateController.start(name)
        local player = Services.Players:FindFirstChild(name)
        if not player or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
            notify("Spectate", "Spieler nicht gefunden")
            return
        end
        SpectateController.target = player
        UiState.spectating = true
        local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            Camera.CameraSubject = humanoid
        end
        notify("Spectate", "Spectating " .. player.DisplayName)
    end

    function SpectateController.stop()
        local humanoid = CharacterController.getHumanoid()
        if humanoid then
            Camera.CameraSubject = humanoid
        end
        UiState.spectating = false
        SpectateController.target = nil
    end

    local ClickTpController = {}

    function ClickTpController.teleport()
        local root = CharacterController.getRoot()
        if not root then
            return
        end
        local mouse = Services.UserInputService:GetMouseLocation()
        local ray = Camera:ViewportPointToRay(mouse.X, mouse.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character }
        local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
        if result then
            root.CFrame = CFrame.new(result.Position + Vector3.new(0, 4, 0))
        end
    end

    local function teleportToPlayer(name)
        local target = Services.Players:FindFirstChild(name)
        local root = CharacterController.getRoot()
        local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if not root or not targetRoot then
            notify("Teleport", "Spieler nicht erreichbar")
            return
        end
        root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
    end

    local function teleportToCashPad()
        local root = CharacterController.getRoot()
        local pad = CashController.findClosestPad()
        if not root or not pad then
            notify("Teleport", "Kein CollectPad gefunden")
            return
        end
        root.CFrame = pad.CFrame + Vector3.new(0, 3, 0)
    end

    local MainTab = Window:CreateTab({ name = "Main" })
    local EspTab = Window:CreateTab({ name = "ESP" })
    local AimTab = Window:CreateTab({ name = "Aimbot" })
    local MovementTab = Window:CreateTab({ name = "Movement" })
    local TeleportTab = Window:CreateTab({ name = "Teleport" })
    local CashTab = Window:CreateTab({ name = "Cash" })
    local VisualsTab = Window:CreateTab({ name = "Visuals" })
    local ServerTab = Window:CreateTab({ name = "Server" })
    local MiscTab = Window:CreateTab({ name = "Misc" })

    local function loadRemoteScript(url, label)
        local success = pcall(function()
            loadstring(game:HttpGet(url))()
        end)
        notify("Military Hub", success and (label .. " geladen") or (label .. " fehlgeschlagen"))
    end

    MainTab:CreateButton({
        name = "Invisible laden",
        callback = function()
            loadRemoteScript("https://gistpad.com/raw/invisible-by-coolstudios", "Invisible")
        end,
    })

    MainTab:CreateButton({
        name = "Fly2 laden",
        callback = function()
            loadRemoteScript("https://gistpad.com/raw/fly2-by-coolstudios", "Fly2")
        end,
    })

    MainTab:CreateButton({
        name = "Beides laden",
        callback = function()
            loadRemoteScript("https://gistpad.com/raw/invisible-by-coolstudios", "Invisible")
            task.wait(0.5)
            loadRemoteScript("https://gistpad.com/raw/fly2-by-coolstudios", "Fly2")
        end,
    })

    EspTab:CreateToggle({
        name = "ESP aktiv",
        flag = "EspActive",
        value = Settings.esp.enabled,
        callback = function(value)
            Settings.esp.enabled = value
        end,
    })

    EspTab:CreateToggle({
        name = "Name",
        flag = "EspName",
        value = Settings.esp.showName,
        callback = function(value)
            Settings.esp.showName = value
        end,
    })

    EspTab:CreateToggle({
        name = "Health",
        flag = "EspHealth",
        value = Settings.esp.showHealth,
        callback = function(value)
            Settings.esp.showHealth = value
        end,
    })

    EspTab:CreateToggle({
        name = "Distance",
        flag = "EspDistance",
        value = Settings.esp.showDistance,
        callback = function(value)
            Settings.esp.showDistance = value
        end,
    })

    EspTab:CreateToggle({
        name = "Speed",
        flag = "EspSpeed",
        value = Settings.esp.showSpeed,
        callback = function(value)
            Settings.esp.showSpeed = value
        end,
    })

    EspTab:CreateToggle({
        name = "Outline",
        flag = "EspOutline",
        value = Settings.esp.showOutline,
        callback = function(value)
            Settings.esp.showOutline = value
        end,
    })

    EspTab:CreateToggle({
        name = "Fill",
        flag = "EspFill",
        value = Settings.esp.showFill,
        callback = function(value)
            Settings.esp.showFill = value
        end,
    })

    EspTab:CreateColorPicker({
        name = "Farbe",
        flag = "EspColor",
        value = Settings.esp.color,
        callback = function(value)
            Settings.esp.color = value
        end,
    })

    EspTab:CreateButton({
        name = "Cash-Pads markieren",
        callback = function()
            local pads = CashController.findPads()
            for _, pad in ipairs(pads) do
                pcall(function()
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "MilitaryHubPad"
                    highlight.FillColor = Color3.fromRGB(0, 255, 120)
                    highlight.OutlineColor = Color3.fromRGB(0, 255, 120)
                    highlight.FillTransparency = 0.5
                    highlight.Adornee = pad
                    highlight.Parent = pad
                end)
            end
            notify("Cash", string.format("%d Pads markiert", #pads))
        end,
    })

    AimTab:CreateToggle({
        name = "Aimbot (Rechtsklick)",
        flag = "Aimbot",
        value = Settings.aim.enabled,
        callback = function(value)
            Settings.aim.enabled = value
        end,
    })

    AimTab:CreateToggle({
        name = "Wall Check",
        flag = "AimWallCheck",
        value = Settings.aim.wallCheck,
        callback = function(value)
            Settings.aim.wallCheck = value
        end,
    })

    AimTab:CreateSlider({
        name = "FOV",
        flag = "AimFov",
        range = { 50, 500 },
        increment = 5,
        value = Settings.aim.fov,
        callback = function(value)
            Settings.aim.fov = value
        end,
    })

    AimTab:CreateSlider({
        name = "Smoothness",
        flag = "AimSmoothness",
        range = { 1, 10 },
        increment = 1,
        value = Settings.aim.smoothness,
        callback = function(value)
            Settings.aim.smoothness = value
        end,
    })

    local friendDropdown

    friendDropdown = AimTab:CreateDropdown({
        name = "Friendly",
        flag = "AimFriendly",
        options = getOtherPlayerNames(),
        multiSelect = true,
        callback = function(selected)
            Friends = {}
            for _, name in ipairs(selected or {}) do
                Friends[name] = true
            end
        end,
    })

    AimTab:CreateButton({
        name = "Friendly Liste aktualisieren",
        callback = function()
            local names = getOtherPlayerNames()
            pcall(function()
                friendDropdown:Refresh(names)
            end)
            notify("Aimbot", string.format("%d Spieler geladen", #names))
        end,
    })

    MovementTab:CreateSlider({
        name = "WalkSpeed",
        flag = "WalkSpeed",
        range = { 16, 300 },
        increment = 1,
        value = Settings.movement.walkSpeed,
        callback = function(value)
            Settings.movement.walkSpeed = value
            CharacterController.applyMovement()
        end,
    })

    MovementTab:CreateSlider({
        name = "JumpPower",
        flag = "JumpPower",
        range = { 50, 300 },
        increment = 1,
        value = Settings.movement.jumpPower,
        callback = function(value)
            Settings.movement.jumpPower = value
            CharacterController.applyMovement()
        end,
    })

    MovementTab:CreateToggle({
        name = "Noclip (Taste N)",
        flag = "NoclipToggle",
        value = Settings.movement.noclip,
        callback = function(value)
            Settings.movement.noclip = value
        end,
    })

    MovementTab:CreateToggle({
        name = "Infinite Jump",
        flag = "InfiniteJump",
        value = Settings.movement.infiniteJump,
        callback = function(value)
            Settings.movement.infiniteJump = value
        end,
    })

    MovementTab:CreateButton({
        name = "Movement zurücksetzen",
        callback = function()
            Settings.movement.walkSpeed = Defaults.movement.walkSpeed
            Settings.movement.jumpPower = Defaults.movement.jumpPower
            CharacterController.applyMovement()
            notify("Movement", "Zurückgesetzt")
        end,
    })

    local teleportDropdown

    teleportDropdown = TeleportTab:CreateDropdown({
        name = "Spieler",
        flag = "TeleportPlayer",
        options = getOtherPlayerNames(),
        multiSelect = false,
        callback = function(selected)
            if type(selected) == "table" then
                UiState.targetPlayer = selected[1]
            else
                UiState.targetPlayer = selected
            end
        end,
    })

    TeleportTab:CreateButton({
        name = "Zu Spieler teleportieren",
        callback = function()
            if not UiState.targetPlayer then
                notify("Teleport", "Kein Spieler gewählt")
                return
            end
            teleportToPlayer(UiState.targetPlayer)
            notify("Teleport", "Zu " .. UiState.targetPlayer .. " teleportiert")
        end,
    })

    TeleportTab:CreateButton({
        name = "Zum nächsten Cash-Pad",
        callback = function()
            teleportToCashPad()
        end,
    })

    TeleportTab:CreateToggle({
        name = "Click-TP (Taste T)",
        flag = "ClickTp",
        value = Settings.misc.clickTp,
        callback = function(value)
            Settings.misc.clickTp = value
        end,
    })

    local spectateDropdown

    spectateDropdown = TeleportTab:CreateDropdown({
        name = "Spectate Spieler",
        flag = "SpectatePlayer",
        options = getOtherPlayerNames(),
        multiSelect = false,
        callback = function() end,
    })

    TeleportTab:CreateButton({
        name = "Spectate starten",
        callback = function()
            local name = spectateDropdown and spectateDropdown.GetValue and nil
            local selected = nil
            pcall(function()
                selected = spectateDropdown:GetValue()
            end)
            name = type(selected) == "table" and selected[1] or selected
            if name then
                SpectateController.start(name)
            else
                notify("Spectate", "Kein Spieler gewählt")
            end
        end,
    })

    TeleportTab:CreateButton({
        name = "Spectate stoppen",
        callback = function()
            SpectateController.stop()
            notify("Spectate", "Gestoppt")
        end,
    })

    CashTab:CreateToggle({
        name = "Auto Cash",
        flag = "AutoCash",
        value = Settings.cash.enabled,
        callback = function(value)
            Settings.cash.enabled = value
        end,
    })

    CashTab:CreateSlider({
        name = "Cash Delay",
        flag = "CashDelay",
        range = { 0.5, 5 },
        increment = 0.5,
        value = Settings.cash.delay,
        callback = function(value)
            Settings.cash.delay = value
        end,
    })

    CashTab:CreateButton({
        name = "Jetzt sammeln",
        callback = function()
            task.spawn(CashController.collect)
        end,
    })

    CashTab:CreateButton({
        name = "Pads zählen",
        callback = function()
            notify("Cash", string.format("%d CollectPads gefunden", #CashController.findPads()))
        end,
    })

    VisualsTab:CreateToggle({
        name = "Fullbright",
        flag = "Fullbright",
        value = Settings.visuals.fullbright,
        callback = function(value)
            Settings.visuals.fullbright = value
            VisualsController.applyLighting()
        end,
    })

    VisualsTab:CreateToggle({
        name = "Nebel entfernen",
        flag = "NoFog",
        value = Settings.visuals.noFog,
        callback = function(value)
            Settings.visuals.noFog = value
            VisualsController.applyLighting()
        end,
    })

    VisualsTab:CreateToggle({
        name = "FPS Boost (Texturen/Partikel aus)",
        flag = "FpsBoost",
        value = Settings.visuals.fpsBoost,
        callback = function(value)
            Settings.visuals.fpsBoost = value
            VisualsController.setFpsBoost(value)
        end,
    })

    VisualsTab:CreateToggle({
        name = "Grass entfernen",
        flag = "RemoveGrass",
        value = Settings.visuals.removeGrass,
        callback = function(value)
            Settings.visuals.removeGrass = value
            VisualsController.setRemoveGrass(value)
        end,
    })

    VisualsTab:CreateSlider({
        name = "Kamera FOV",
        flag = "CameraFov",
        range = { 50, 120 },
        increment = 1,
        value = Settings.visuals.cameraFov,
        callback = function(value)
            Settings.visuals.cameraFov = value
            Camera.FieldOfView = value
        end,
    })

    ServerTab:CreateToggle({
        name = "Auto Rejoin (bei Kick/Error)",
        flag = "AutoRejoin",
        value = Settings.misc.autoRejoin,
        callback = function(value)
            Settings.misc.autoRejoin = value
            if value then
                ServerController.enableAutoRejoin()
            end
        end,
    })

    ServerTab:CreateButton({
        name = "Rejoin",
        callback = function()
            ServerController.rejoin()
        end,
    })

    ServerTab:CreateButton({
        name = "Server Hop",
        callback = function()
            ServerController.serverHop()
        end,
    })

    ServerTab:CreateButton({
        name = "Spielerzahl anzeigen",
        callback = function()
            notify("Server", string.format("%d Spieler im Server", ServerController.getServerPlayers()))
        end,
    })

    MiscTab:CreateToggle({
        name = "Anti-AFK",
        flag = "AntiAfk",
        value = Settings.misc.antiAfk,
        callback = function(value)
            Settings.misc.antiAfk = value
        end,
    })

    MiscTab:CreateToggle({
        name = "Auto Prompt (Plots)",
        flag = "AutoPrompt",
        value = Settings.misc.autoPrompt,
        callback = function(value)
            Settings.misc.autoPrompt = value
        end,
    })

    MiscTab:CreateButton({
        name = "Unload",
        callback = function()
            UiState.running = false
            EspController.clear()
            VisualsController.setFpsBoost(false)
            VisualsController.setRemoveGrass(false)
            VisualsController.restore()
            Camera.FieldOfView = UiState.oldFov
            SpectateController.stop()
            if FovCircle then
                pcall(function()
                    FovCircle:Remove()
                end)
            end
            for _, connection in ipairs(Connections) do
                pcall(function()
                    connection:Disconnect()
                end)
            end
            Connections = {}
            pcall(function()
                Window:Unload()
            end)
        end,
    })

    addConnection(Services.UserInputService.JumpRequest, function()
        if not Settings.movement.infiniteJump then
            return
        end
        local humanoid = CharacterController.getHumanoid()
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)

    addConnection(Services.UserInputService.InputBegan, function(input, gameProcessed)
        if gameProcessed then
            return
        end
        if input.KeyCode == Settings.keys.noclip then
            Settings.movement.noclip = not Settings.movement.noclip
            notify("Movement", Settings.movement.noclip and "Noclip AN" or "Noclip AUS")
        elseif input.KeyCode == Settings.keys.clickTp then
            if Settings.misc.clickTp then
                ClickTpController.teleport()
            end
        end
    end)

    addConnection(LocalPlayer.Idled, function()
        if not Settings.misc.antiAfk then
            return
        end
        pcall(function()
            Services.VirtualUser:CaptureController()
            Services.VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end)

    addConnection(LocalPlayer.CharacterAdded, function()
        task.wait(0.5)
        CharacterController.applyMovement()
        VisualsController.applyLighting()
    end)

    addConnection(LocalPlayer.CharacterRemoving, function()
        for player in pairs(EspController.objects) do
            EspController.remove(player)
        end
    end)

    addConnection(Services.Players.PlayerRemoving, function(player)
        EspController.remove(player)
    end)

    local FovCircle = nil

    pcall(function()
        FovCircle = Drawing.new("Circle")
        FovCircle.Thickness = 1
        FovCircle.NumSides = 64
        FovCircle.Filled = false
        FovCircle.Color = Color3.fromRGB(255, 255, 255)
        FovCircle.Transparency = 0.7
        FovCircle.Visible = false
    end)

    local lastCashTick = 0
    local lastPromptTick = 0

    addConnection(Services.RunService.RenderStepped, function()
        if not UiState.running then
            return
        end

        local character = CharacterController.getCharacter()

        if Settings.movement.noclip and character then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end

        EspController.update()

        if FovCircle then
            FovCircle.Visible = Settings.aim.enabled
            if Settings.aim.enabled then
                local mouse = Services.UserInputService:GetMouseLocation()
                FovCircle.Position = Vector2.new(mouse.X, mouse.Y)
                FovCircle.Radius = Settings.aim.fov
            end
        end

        if Settings.aim.enabled and AimController.isHoldingAim() then
            local target = AimController.findTarget()
            if target then
                AimController.focus(target)
            end
        end

        if UiState.spectating and SpectateController.target then
            local targetHumanoid = SpectateController.target.Character
                and SpectateController.target.Character:FindFirstChildOfClass("Humanoid")
            if targetHumanoid then
                Camera.CameraSubject = targetHumanoid
            else
                SpectateController.stop()
            end
        end

        local now = os.clock()

        if Settings.cash.enabled and not CashController.collecting and now - lastCashTick >= Settings.cash.delay then
            lastCashTick = now
            task.spawn(CashController.collect)
        end

        if Settings.misc.autoPrompt and now - lastPromptTick >= 0.5 then
            lastPromptTick = now
            local plots = workspace:FindFirstChild("Plots")
            local root = CharacterController.getRoot()
            if plots and root and character then
                for _, descendant in ipairs(plots:GetDescendants()) do
                    if descendant:IsA("ProximityPrompt") and descendant.Enabled then
                        local anchor = descendant.Parent
                        if anchor and anchor:IsA("BasePart")
                            and (anchor.Position - root.Position).Magnitude <= descendant.MaxActivationDistance
                        then
                            pcall(function()
                                fireproximityprompt(descendant)
                            end)
                        end
                    end
                end
            end
        end
    end)

    notify("Military Hub", "geladen")
end)

if not ok then
    warn("Military Hub Fehler: " .. tostring(err))
end