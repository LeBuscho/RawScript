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
        ReplicatedStorage = game:GetService("ReplicatedStorage"),
    }

    local LocalPlayer = Services.Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local WeaponConfig
    pcall(function()
        WeaponConfig = require(Services.ReplicatedStorage:WaitForChild("WeaponConfig", 10))
    end)

    local WeaponRemotes = Services.ReplicatedStorage:FindFirstChild("WeaponRemotes")
    local FireRemote = WeaponRemotes and WeaponRemotes:FindFirstChild("Fire")
    local ReloadRemote = WeaponRemotes and WeaponRemotes:FindFirstChild("Reload")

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

    local MainTab = Window:CreateTab({ name = "Main" })
    local EspTab = Window:CreateTab({ name = "ESP" })
    local AimTab = Window:CreateTab({ name = "Aimbot" })
    local AutoKillTab = Window:CreateTab({ name = "Auto Kill" })
    local DodgeTab = Window:CreateTab({ name = "Bullet Dodge" })
    local MovementTab = Window:CreateTab({ name = "Movement" })
    local TeleportTab = Window:CreateTab({ name = "Teleport" })
    local CashTab = Window:CreateTab({ name = "Cash" })
    local VisualsTab = Window:CreateTab({ name = "Visuals" })
    local ServerTab = Window:CreateTab({ name = "Server" })
    local MiscTab = Window:CreateTab({ name = "Misc" })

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
        autoKill = {
            enabled = false,
            tpDistance = 4,
            repath = 10,
            maxTime = 12,
            roundDelay = 0.4,
            spoofInstance = true,
            returnAfterShoot = false,
            weapon = "",
        },
        dodge = {
            enabled = false,
            radius = 7,
            distance = 9,
            scan = 70,
            cooldown = 0.22,
            minSpeed = 60,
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
            autoKill = Enum.KeyCode.K,
            dodge = Enum.KeyCode.J,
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
    }
    local Friends = {}
    local Connections = {}
    local killDot, dodgeDot, statusGui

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

    function CharacterController.seated()
        local humanoid = CharacterController.getHumanoid()
        return humanoid ~= nil and humanoid.SeatPart ~= nil
    end

    function CharacterController.getGun()
        local character = LocalPlayer.Character
        if not character then
            return nil
        end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") then
                local data = WeaponConfig and WeaponConfig.Weapons and WeaponConfig.Weapons[child.Name]
                if data and not data.Melee then
                    return child
                end
            end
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

    local function buildStatusDots()
        statusGui = Instance.new("ScreenGui")
        statusGui.Name = "BulletDodgeStatus"
        statusGui.ResetOnSpawn = false
        statusGui.IgnoreGuiInset = true
        statusGui.DisplayOrder = 50
        statusGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

        local holder = Instance.new("Frame")
        holder.AnchorPoint = Vector2.new(0.5, 0)
        holder.Position = UDim2.new(0.5, 0, 0, 10)
        holder.Size = UDim2.fromOffset(28, 8)
        holder.BackgroundTransparency = 1
        holder.Parent = statusGui

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        layout.Padding = UDim.new(0, 8)
        layout.Parent = holder

        local function dot(color)
            local frame = Instance.new("Frame")
            frame.Size = UDim2.fromOffset(8, 8)
            frame.BackgroundColor3 = color
            frame.BackgroundTransparency = 0.8
            frame.BorderSizePixel = 0
            frame.Parent = holder
            local corner = Instance.new("UICorner", frame)
            corner.CornerRadius = UDim.new(1, 0)
            return frame
        end

        killDot = dot(Color3.fromRGB(255, 85, 85))
        dodgeDot = dot(Color3.fromRGB(90, 220, 255))
    end

    buildStatusDots()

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

    function AimController.findTargetAnyWall()
        local previous = Settings.aim.wallCheck
        Settings.aim.wallCheck = false
        local target = AimController.findTarget()
        Settings.aim.wallCheck = previous
        return target
    end

    function AimController.isHolding(button)
        return Services.UserInputService:IsMouseButtonPressed(button)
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
    VisualsController.hiddenObjects = {}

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
            for _, descendant in ipairs(workspace:GetDescendants()) do
                if descendant:IsA("BasePart") and (descendant.Material == Enum.Material.Neon or descendant.Material == Enum.Material.Glass) then
                    descendant.Material = Enum.Material.SmoothPlastic
                end
                if descendant:IsA("ParticleEmitter") or descendant:IsA("Smoke") or descendant:IsA("Fire") or descendant:IsA("Sparkles") then
                    descendant.Enabled = false
                    table.insert(VisualsController.hiddenObjects, descendant)
                end
                if descendant:IsA("Texture") or descendant:IsA("Decal") then
                    descendant.Transparency = 1
                    table.insert(VisualsController.hiddenObjects, descendant)
                end
            end
        else
            for _, object in ipairs(VisualsController.hiddenObjects) do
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
            VisualsController.hiddenObjects = {}
        end
    end

    function VisualsController.setRemoveGrass(state)
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.Decoration = not state
        end
    end

    local ServerController = {}

    function ServerController.rejoin()
        Services.TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end

    function ServerController.enableAutoRejoin()
        addConnection(Services.GuiService.ErrorMessageChanged, function(message)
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

    local AutoKillController = {
        remote = nil,
        template = nil,
        aiming = nil,
        running = false,
        session = 0,
    }

    function AutoKillController.resolveRemote()
        local weaponRemotes = Services.ReplicatedStorage:FindFirstChild("WeaponRemotes")
        local fire = weaponRemotes and weaponRemotes:FindFirstChild("Fire")
        if fire then
            return fire
        end
        for _, remote in ipairs(Services.ReplicatedStorage:GetDescendants()) do
            if remote:IsA("RemoteEvent") and remote.Name:lower():find("fire") then
                return remote
            end
        end
        return nil
    end

    AutoKillController.remote = FireRemote or AutoKillController.resolveRemote()

    pcall(function()
        local originalNamecall
        originalNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if method == "FireServer" and AutoKillController.remote and self == AutoKillController.remote then
                AutoKillController.template = table.pack(...)
            end
            return originalNamecall(self, ...)
        end)
    end)

    function AutoKillController.buildArgs(target)
        local character = target.Character
        local head = character and character:FindFirstChild("Head")
        if not head then
            return nil
        end

        local tool = CharacterController.getGun()
        local weapon = Settings.autoKill.weapon
        if type(weapon) ~= "string" or weapon == "" then
            weapon = tool and tool.Name or "Sniper"
        end

        local template = AutoKillController.template
        if template and template.n and template.n > 0 then
            local args = {}
            for index = 1, template.n do
                local value = template[index]
                local valueType = typeof(value)
                if valueType == "Vector3" then
                    args[index] = head.Position
                elseif valueType == "CFrame" then
                    args[index] = CFrame.new(head.Position)
                elseif valueType == "Instance" and Settings.autoKill.spoofInstance then
                    args[index] = head
                else
                    args[index] = value
                end
            end
            return args
        end

        return { weapon, head.Position, Settings.autoKill.spoofInstance and head or character, head.Position }
    end

    function AutoKillController.fireAt(target)
        if not AutoKillController.remote then
            AutoKillController.remote = AutoKillController.resolveRemote()
        end
        if not AutoKillController.remote or not target then
            return false
        end

        local args = AutoKillController.buildArgs(target)
        if not args then
            return false
        end

        return pcall(function()
            AutoKillController.remote:FireServer(table.unpack(args))
        end)
    end

    function AutoKillController.teleportBehind(target)
        local root = CharacterController.getRoot()
        local targetRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if not root or not targetRoot then
            return
        end
        root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, Settings.autoKill.tpDistance)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    function AutoKillController.killTarget(player, session)
        if session and session ~= AutoKillController.session then
            return false
        end

        local character = player.Character
        local root = CharacterController.getRoot()
        if not character or not root then
            return false
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local targetRoot = character:FindFirstChild("HumanoidRootPart")
        local head = character:FindFirstChild("Head")
        if not (humanoid and targetRoot and head) or humanoid.Health <= 0 then
            return false
        end

        local tool = CharacterController.getGun()
        if not tool then
            return false
        end

        local data = WeaponConfig and WeaponConfig.Weapons and WeaponConfig.Weapons[tool.Name]
        local cooldown = (data and data.Cooldown) or 0.12

        AutoKillController.teleportBehind(player)
        AutoKillController.aiming = head
        task.wait(0.1)

        local deadline = os.clock() + Settings.autoKill.maxTime
        local lastPath = os.clock()

        while Settings.autoKill.enabled
            and player.Parent
            and os.clock() < deadline
            and (not session or session == AutoKillController.session)
        do
            local current = player.Character
            if not current then
                break
            end

            local hum = current:FindFirstChildOfClass("Humanoid")
            local hd = current:FindFirstChild("Head")
            local hr = current:FindFirstChild("HumanoidRootPart")
            if not (hum and hd and hr) or hum.Health <= 0 then
                break
            end

            if not tool.Parent then
                tool = CharacterController.getGun()
                if not tool then
                    break
                end
            end

            AutoKillController.aiming = hd

            local ownRoot = CharacterController.getRoot()
            if not ownRoot then
                break
            end

            if os.clock() - lastPath >= 0.35 and (hr.Position - ownRoot.Position).Magnitude > Settings.autoKill.repath then
                ownRoot.CFrame = hr.CFrame * CFrame.new(0, 0, Settings.autoKill.tpDistance)
                ownRoot.AssemblyLinearVelocity = Vector3.zero
                lastPath = os.clock()
                task.wait(0.08)
            end

            local ammo = tool:GetAttribute("Ammo")
            if ammo and ammo <= 0 then
                if ReloadRemote then
                    ReloadRemote:FireServer(tool.Name)
                end
                task.wait(math.max(cooldown, 0.25))
            else
                AutoKillController.fireAt(player)
                task.wait(cooldown)
            end
        end

        AutoKillController.aiming = nil
        return true
    end

    function AutoKillController.collectTargets(root)
        local list = {}
        for _, player in ipairs(Services.Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Parent then
                local character = player.Character
                local hum = character and character:FindFirstChildOfClass("Humanoid")
                local hr = character and character:FindFirstChild("HumanoidRootPart")
                if hum and hr and hum.Health > 0 then
                    table.insert(list, { player = player, dist = (hr.Position - root.Position).Magnitude })
                end
            end
        end
        table.sort(list, function(a, b)
            return a.dist < b.dist
        end)
        return list
    end

    function AutoKillController.pass(session)
        if session ~= AutoKillController.session then
            return 0
        end

        local root = CharacterController.getRoot()
        if not root or not CharacterController.getHumanoid() then
            return 0
        end
        if not CharacterController.getGun() then
            return 0
        end

        local origin = root.CFrame
        local list = AutoKillController.collectTargets(root)
        local count = 0

        for _, entry in ipairs(list) do
            if not Settings.autoKill.enabled or session ~= AutoKillController.session then
                break
            end
            AutoKillController.killTarget(entry.player, session)
            count = count + 1
        end

        if Settings.autoKill.returnAfterShoot and session == AutoKillController.session then
            local ownRoot = CharacterController.getRoot()
            if ownRoot then
                ownRoot.CFrame = origin
                ownRoot.AssemblyLinearVelocity = Vector3.zero
                ownRoot.AssemblyAngularVelocity = Vector3.zero
            end
        end

        return count
    end

    function AutoKillController.loop(session)
        while Settings.autoKill.enabled and session == AutoKillController.session do
            AutoKillController.running = true
            local passOk, result = pcall(AutoKillController.pass, session)
            AutoKillController.running = false

            if not passOk then
                warn("[AutoKill] " .. tostring(result))
            elseif result == 0 then
                task.wait(0.3)
            end

            if not Settings.autoKill.enabled or session ~= AutoKillController.session then
                break
            end

            task.wait(Settings.autoKill.roundDelay)
        end

        AutoKillController.aiming = nil
    end

    function AutoKillController.start()
        if not Settings.autoKill.enabled then
            return
        end
        AutoKillController.session = AutoKillController.session + 1
        local session = AutoKillController.session
        if killDot then
            killDot.BackgroundTransparency = 0.15
        end
        task.spawn(function()
            AutoKillController.loop(session)
        end)
    end

    function AutoKillController.setEnabled(state)
        Settings.autoKill.enabled = state
        if killDot then
            killDot.BackgroundTransparency = state and 0.15 or 0.8
        end
        if state then
            AutoKillController.start()
        else
            AutoKillController.session = AutoKillController.session + 1
            AutoKillController.aiming = nil
        end
    end

    function AutoKillController.testNearest()
        local target = AimController.findTargetAnyWall()
        if not target then
            notify("Auto Kill", "Kein Ziel im FOV")
            return
        end
        if not CharacterController.getGun() then
            notify("Auto Kill", "Keine Waffe ausgerüstet")
            return
        end
        task.spawn(function()
            AutoKillController.killTarget(target)
        end)
        notify("Auto Kill", "Angriff auf " .. target.Name .. " gestartet")
    end

    Services.RunService:BindToRenderStep("MilitaryHubKillLock", Enum.RenderPriority.Camera.Value + 8, function()
        local head = AutoKillController.aiming
        if not head or not head.Parent then
            return
        end
        local cam = workspace.CurrentCamera
        if cam then
            cam.CFrame = CFrame.new(cam.CFrame.Position, head.Position)
        end
    end)

    local DodgeController = {}
    DodgeController.bullets = {}
    DodgeController.last = 0

    local function trackBullet(part)
        if not part:IsA("BasePart") then
            return
        end
        if part.Anchored then
            return
        end
        local character = LocalPlayer.Character
        if character and part:IsDescendantOf(character) then
            return
        end
        local size = part.Size
        if math.max(size.X, size.Y, size.Z) > 5 then
            return
        end
        DodgeController.bullets[part] = true
    end

    addConnection(workspace.DescendantAdded, trackBullet)
    for _, descendant in ipairs(workspace:GetDescendants()) do
        trackBullet(descendant)
    end

    function DodgeController.step()
        if not Settings.dodge.enabled or CharacterController.seated() then
            return
        end

        local root = CharacterController.getRoot()
        local humanoid = CharacterController.getHumanoid()
        if not root or not humanoid then
            return
        end
        if os.clock() - DodgeController.last < Settings.dodge.cooldown then
            return
        end

        local origin = root.Position

        for part in pairs(DodgeController.bullets) do
            if not part.Parent then
                DodgeController.bullets[part] = nil
            else
                local velocity = part.AssemblyLinearVelocity
                local speed = velocity.Magnitude

                if speed >= Settings.dodge.minSpeed then
                    local offset = origin - part.Position
                    if offset.Magnitude <= Settings.dodge.scan then
                        local eta = offset:Dot(velocity) / (speed * speed)
                        if eta > 0 and eta < 0.7 then
                            local miss = offset - velocity * eta
                            if miss.Magnitude < Settings.dodge.radius then
                                local dir = velocity.Unit:Cross(Vector3.y)
                                if dir.Magnitude < 0.15 then
                                    dir = Vector3.x
                                end
                                dir = dir.Unit

                                local sideOffset = miss:Dot(dir)
                                local side
                                if math.abs(sideOffset) > 0.6 then
                                    side = sideOffset > 0 and 1 or -1
                                else
                                    side = math.random() < 0.5 and -1 or 1
                                end

                                local goal = origin + dir * (side * Settings.dodge.distance)
                                goal = Vector3.new(goal.X, origin.Y, goal.Z)

                                root.CFrame = CFrame.new(goal) * (root.CFrame - origin)
                                root.AssemblyLinearVelocity = Vector3.zero
                                DodgeController.last = os.clock()
                                DodgeController.bullets[part] = nil
                                break
                            end
                        end
                    end
                end
            end
        end
    end

    function DodgeController.setEnabled(state)
        Settings.dodge.enabled = state
        if dodgeDot then
            dodgeDot.BackgroundTransparency = state and 0.15 or 0.8
        end
        if not state then
            table.clear(DodgeController.bullets)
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

    AutoKillTab:CreateToggle({
        name = "Auto Kill Loop (Taste K)",
        flag = "AutoKillLoop",
        value = Settings.autoKill.enabled,
        callback = function(value)
            AutoKillController.setEnabled(value)
        end,
    })

    AutoKillTab:CreateToggle({
        name = "Nach Runde zurück teleportieren",
        flag = "AutoKillReturn",
        value = Settings.autoKill.returnAfterShoot,
        callback = function(value)
            Settings.autoKill.returnAfterShoot = value
        end,
    })

    AutoKillTab:CreateToggle({
        name = "Instance spoofen (Head statt Original)",
        flag = "AutoKillInstance",
        value = Settings.autoKill.spoofInstance,
        callback = function(value)
            Settings.autoKill.spoofInstance = value
        end,
    })

    AutoKillTab:CreateSlider({
        name = "TP Distanz (Studs)",
        flag = "AutoKillTpDistance",
        range = { 1, 10 },
        increment = 0.5,
        value = Settings.autoKill.tpDistance,
        callback = function(value)
            Settings.autoKill.tpDistance = value
        end,
    })

    AutoKillTab:CreateSlider({
        name = "Nachziehen ab Distanz",
        flag = "AutoKillRepath",
        range = { 2, 40 },
        increment = 1,
        value = Settings.autoKill.repath,
        callback = function(value)
            Settings.autoKill.repath = value
        end,
    })

    AutoKillTab:CreateSlider({
        name = "Max Zeit pro Ziel",
        flag = "AutoKillMaxTime",
        range = { 3, 30 },
        increment = 1,
        value = Settings.autoKill.maxTime,
        callback = function(value)
            Settings.autoKill.maxTime = value
        end,
    })

    AutoKillTab:CreateSlider({
        name = "Runden-Pause",
        flag = "AutoKillRoundDelay",
        range = { 0.1, 3 },
        increment = 0.1,
        value = Settings.autoKill.roundDelay,
        callback = function(value)
            Settings.autoKill.roundDelay = value
        end,
    })

    AutoKillTab:CreateInput({
        name = "Waffe (leer = ausgerüstet)",
        flag = "AutoKillWeapon",
        placeholder = "Sniper",
        removeTextAfterFocusLost = false,
        callback = function(value)
            Settings.autoKill.weapon = value
        end,
    })

    AutoKillTab:CreateButton({
        name = "Angriff testen (nächstes Ziel)",
        callback = function()
            AutoKillController.testNearest()
        end,
    })

    AutoKillTab:CreateButton({
        name = "Letztes Fire-Call-Format anzeigen",
        callback = function()
            if not AutoKillController.template then
                notify("Auto Kill", "Noch kein Call - einmal manuell schießen")
                return
            end
            local parts = {}
            for index = 1, AutoKillController.template.n do
                local value = AutoKillController.template[index]
                local valueType = typeof(value)
                if valueType == "Instance" then
                    parts[index] = value:GetFullName()
                elseif valueType == "Vector3" then
                    parts[index] = string.format("V3(%.1f|%.1f|%.1f)", value.X, value.Y, value.Z)
                else
                    parts[index] = tostring(value)
                end
            end
            notify("Auto Kill", table.concat(parts, "  |  "))
            print("[Military Hub] Fire-Template:", table.unpack(parts))
        end,
    })

    AutoKillTab:CreateButton({
        name = "Fire Remote neu suchen",
        callback = function()
            AutoKillController.remote = AutoKillController.resolveRemote()
            if AutoKillController.remote then
                notify("Auto Kill", "Remote: " .. AutoKillController.remote:GetFullName())
            else
                notify("Auto Kill", "Kein Fire-Remote gefunden")
            end
        end,
    })

    DodgeTab:CreateToggle({
        name = "Bullet Dodge (Taste J)",
        flag = "DodgeEnabled",
        value = Settings.dodge.enabled,
        callback = function(value)
            DodgeController.setEnabled(value)
        end,
    })

    DodgeTab:CreateSlider({
        name = "Trefferradius",
        flag = "DodgeRadius",
        range = { 3, 20 },
        increment = 0.5,
        value = Settings.dodge.radius,
        callback = function(value)
            Settings.dodge.radius = value
        end,
    })

    DodgeTab:CreateSlider({
        name = "Ausweichdistanz",
        flag = "DodgeDistance",
        range = { 3, 25 },
        increment = 0.5,
        value = Settings.dodge.distance,
        callback = function(value)
            Settings.dodge.distance = value
        end,
    })

    DodgeTab:CreateSlider({
        name = "Scan-Radius",
        flag = "DodgeScan",
        range = { 20, 150 },
        increment = 5,
        value = Settings.dodge.scan,
        callback = function(value)
            Settings.dodge.scan = value
        end,
    })

    DodgeTab:CreateSlider({
        name = "Cooldown",
        flag = "DodgeCooldown",
        range = { 0.1, 1 },
        increment = 0.02,
        value = Settings.dodge.cooldown,
        callback = function(value)
            Settings.dodge.cooldown = value
        end,
    })

    DodgeTab:CreateSlider({
        name = "Min Geschwindigkeit",
        flag = "DodgeMinSpeed",
        range = { 30, 300 },
        increment = 5,
        value = Settings.dodge.minSpeed,
        callback = function(value)
            Settings.dodge.minSpeed = value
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
            local selected = nil
            pcall(function()
                selected = spectateDropdown:GetValue()
            end)
            local name = type(selected) == "table" and selected[1] or selected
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
        name = "FPS Boost",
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
        name = "Spielerzahl anzeigen",
        callback = function()
            notify("Server", string.format("%d Spieler im Server", #Services.Players:GetPlayers()))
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
            Settings.autoKill.enabled = false
            Settings.dodge.enabled = false
            AutoKillController.session = AutoKillController.session + 1
            AutoKillController.aiming = nil
            table.clear(DodgeController.bullets)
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
            if statusGui then
                pcall(function()
                    statusGui:Destroy()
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
        elseif input.KeyCode == Settings.keys.autoKill then
            AutoKillController.setEnabled(not Settings.autoKill.enabled)
        elseif input.KeyCode == Settings.keys.dodge then
            DodgeController.setEnabled(not Settings.dodge.enabled)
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
        AutoKillController.aiming = nil
        task.wait(0.5)
        CharacterController.applyMovement()
        VisualsController.applyLighting()
        if Settings.autoKill.enabled then
            AutoKillController.start()
        end
    end)

    addConnection(LocalPlayer.CharacterRemoving, function()
        AutoKillController.aiming = nil
        for player in pairs(EspController.objects) do
            EspController.remove(player)
        end
    end)

    addConnection(Services.Players.PlayerRemoving, function(player)
        EspController.remove(player)
        if SpectateController.target == player then
            SpectateController.stop()
        end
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

        if Settings.aim.enabled and not Settings.autoKill.enabled and AimController.isHolding(Enum.UserInputType.MouseButton2) then
            local target = AimController.findTarget()
            if target then
                AimController.focus(target)
            end
        end

        DodgeController.step()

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