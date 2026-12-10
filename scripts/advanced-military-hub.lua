local VERSION = "3.2"

local ok, err = pcall(function()
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local TeleportService = game:GetService("TeleportService")
    local Lighting = game:GetService("Lighting")
    local VirtualUser = game:GetService("VirtualUser")
    local GuiService = game:GetService("GuiService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    repeat
        task.wait(0.05)
    until Players.LocalPlayer

    local LocalPlayer = Players.LocalPlayer
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
    local Camera = workspace.CurrentCamera

    local Alive = true
    local Connections = {}

    local function bind(signal, fn)
        local connection = signal:Connect(fn)
        Connections[#Connections + 1] = connection
        return connection
    end

    local function disconnectAll()
        for _, connection in ipairs(Connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(Connections)
    end

    local function attempt(fn, ...)
        local args = table.pack(...)
        local ran, result = pcall(fn, table.unpack(args, 1, args.n))
        return ran, result
    end

    local function spawnLoop(fn, ...)
        local args = table.pack(...)
        return task.spawn(function()
            local ran, result = pcall(fn, table.unpack(args, 1, args.n))
            if not ran then
                warn("[Military Hub] " .. tostring(result))
            end
        end)
    end

    local Rayfield
    for _ = 1, 5 do
        local ran, result = pcall(function()
            return loadstring(game:HttpGet("https://sirius.menu/gen2"))()
        end)
        if ran and result then
            Rayfield = result
            break
        end
        task.wait(0.4)
    end
    assert(Rayfield, "UI-Provider nicht erreichbar")

    local Window = Rayfield:CreateWindow({
        name = "Military Hub",
        subtitle = "v" .. VERSION .. " | CoolStudios",
        theme = "amethyst",
        sidebarLayout = true,
        configuration = { autoSave = true, autoLoad = true },
    })

    task.wait(0.4)

    local function notify(title, content, duration)
        pcall(function()
            Window:Notify({ title = title, content = content, duration = duration or 3 })
        end)
    end

    local MainTab = Window:CreateTab({ name = "Main" })
    local EspTab = Window:CreateTab({ name = "ESP" })
    local AimTab = Window:CreateTab({ name = "Aimbot" })
    local FriendlyTab = Window:CreateTab({ name = "Friendly" })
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
            showSpeed = false,
            showOutline = true,
            showFill = true,
            color = Color3.fromRGB(255, 60, 60),
            friendColor = Color3.fromRGB(0, 235, 130),
        },
        aim = { enabled = false, fov = 120, wallCheck = true, smoothness = 3, prediction = 0.05, ignoreFriends = true },
        friendly = { autoDetect = true, baseRadius = 90, blockAim = true },
        autoKill = {
            enabled = false,
            tpDistance = 4,
            repath = 8,
            maxTime = 12,
            roundDelay = 0.4,
            spoofInstance = true,
            returnAfterShoot = false,
            weapon = "",
        },
        dodge = { enabled = false, radius = 7, distance = 9, scan = 70, cooldown = 0.22, minSpeed = 60 },
        movement = { walkSpeed = 16, jumpPower = 50, noclip = false, infiniteJump = false },
        cash = { enabled = false, delay = 1.5, ownPlotOnly = true },
        visuals = { fullbright = false, noFog = false, fpsBoost = false, removeGrass = false, cameraFov = 70 },
        misc = { antiAfk = false, autoPrompt = false, autoRejoin = false, clickTp = false },
        keys = { noclip = Enum.KeyCode.N, clickTp = Enum.KeyCode.T, autoKill = Enum.KeyCode.K, dodge = Enum.KeyCode.J },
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
    local State = {
        targetPlayer = nil,
        spectating = false,
        oldFov = Camera.FieldOfView,
    }

    -- Forward-Declares (müssen vor den Modulen stehen, die sie benutzen)
    local StatePanel = {}
    local Dodge
    local FriendlyDropdown
    local TeleportDropdown
    local SpectateDropdown
    local FovCircle

    local WeaponConfig
    attempt(function()
        WeaponConfig = require(ReplicatedStorage:WaitForChild("WeaponConfig", 15))
    end)

    local Character = {}

    function Character.getRoot()
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        return (root and root:IsA("BasePart")) and root or nil
    end

    function Character.getHumanoid()
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        return (humanoid and humanoid.Health > 0) and humanoid or nil
    end

    function Character.alive()
        return Character.getHumanoid() ~= nil and Character.getRoot() ~= nil
    end

    function Character.seated()
        local humanoid = Character.getHumanoid()
        return humanoid ~= nil and humanoid.SeatPart ~= nil
    end

    function Character.freeze()
        local root = Character.getRoot()
        if not root then
            return
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    function Character.applyMovement()
        local humanoid = Character.getHumanoid()
        if not humanoid then
            return
        end
        humanoid.WalkSpeed = Settings.movement.walkSpeed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = Settings.movement.jumpPower
    end

    local Weapon = {}
    local FireRemote
    local ReloadRemote
    local Template
    local HookInstalled = false

    function Weapon.resolveRemotes()
        local folder = ReplicatedStorage:FindFirstChild("WeaponRemotes")
        if folder then
            FireRemote = FireRemote or folder:FindFirstChild("Fire")
            ReloadRemote = ReloadRemote or folder:FindFirstChild("Reload")
        end
        if not FireRemote then
            for _, child in ipairs(ReplicatedStorage:GetChildren()) do
                local found
                if child:IsA("RemoteEvent") and child.Name:lower():find("fire") then
                    found = child
                else
                    local nested = child:FindFirstChild("Fire")
                    if nested and nested:IsA("RemoteEvent") then
                        found = nested
                    end
                end
                if found then
                    FireRemote = found
                    break
                end
            end
        end
        if not ReloadRemote then
            for _, descendant in ipairs(ReplicatedStorage:GetDescendants()) do
                if descendant:IsA("RemoteEvent") and descendant.Name:lower():find("reload") then
                    ReloadRemote = descendant
                    break
                end
            end
        end
        return FireRemote
    end

    function Weapon.getGun()
        local character = LocalPlayer.Character
        if not character then
            return nil
        end
        local wanted = Settings.autoKill.weapon
        local fallback
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") then
                local data = WeaponConfig and WeaponConfig.Weapons and WeaponConfig.Weapons[child.Name]
                if data and not data.Melee then
                    if wanted ~= "" and child.Name:lower() == wanted:lower() then
                        return child
                    end
                    fallback = fallback or child
                end
            end
        end
        return fallback
    end

    function Weapon.getAmmo(tool)
        if not tool then
            return nil
        end
        local attribute = tool:GetAttribute("Ammo")
        if type(attribute) == "number" then
            return attribute
        end
        for _, key in ipairs({ "Clip", "Magazine", "AmmoInMag", "CurrentAmmo" }) do
            local child = tool:FindFirstChild(key)
            if child and child:IsA("ValueBase") and type(child.Value) == "number" then
                return child.Value
            end
        end
        return nil
    end

    function Weapon.cooldown(tool)
        local data = tool and WeaponConfig and WeaponConfig.Weapons and WeaponConfig.Weapons[tool.Name]
        return math.clamp((data and data.Cooldown) or 0.1, 0.04, 0.5)
    end

    function Weapon.reload(tool)
        if not tool or not ReloadRemote then
            return
        end
        attempt(function()
            ReloadRemote:FireServer(tool.Name)
        end)
    end

    function Weapon.installHook()
        if HookInstalled then
            return
        end
        HookInstalled = true
        attempt(function()
            local original
            original = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                if getnamecallmethod() == "FireServer" and FireRemote and self == FireRemote then
                    Template = table.pack(...)
                end
                return original(self, ...)
            end))
        end)
    end

    Weapon.resolveRemotes()

    function Weapon.buildArgs(head)
        local tool = Weapon.getGun()
        local name = Settings.autoKill.weapon
        if name == "" then
            name = tool and tool.Name or "Sniper"
        end
        if Template and Template.n > 0 then
            local args = {}
            for index = 1, Template.n do
                local value = Template[index]
                local kind = typeof(value)
                if kind == "Vector3" then
                    args[index] = head.Position
                elseif kind == "CFrame" then
                    args[index] = CFrame.new(head.Position)
                elseif kind == "Instance" then
                    args[index] = Settings.autoKill.spoofInstance and head or head.Parent
                elseif kind == "string" and index == 1 then
                    args[index] = name
                else
                    args[index] = value
                end
            end
            return args
        end
        return { name, head.Position, Settings.autoKill.spoofInstance and head or head.Parent, CFrame.new(head.Position) }
    end

    local Friendly = {}
    Friendly.manual = {}
    Friendly.auto = {}

    local function plotFolder()
        for _, name in ipairs({ "Plots", "Tycoons", "Bases", "PlotsFolder" }) do
            local folder = workspace:FindFirstChild(name)
            if folder then
                return folder
            end
        end
        return nil
    end

    local Plot = { byPlayer = {}, last = 0, interval = 2.5 }

    function Plot.rebuild()
        table.clear(Plot.byPlayer)
        local folder = plotFolder()
        if not folder then
            return
        end
        local lookup = {}
        for _, plot in ipairs(folder:GetChildren()) do
            local owner
            local attribute = plot:GetAttribute("Owner") or plot:GetAttribute("OwnerName") or plot:GetAttribute("OwnerId")
            if attribute ~= nil then
                owner = tostring(attribute):lower()
            else
                for _, descendant in ipairs(plot:GetDescendants()) do
                    if descendant:IsA("ObjectValue") and descendant.Value and descendant.Value:IsA("Player") then
                        owner = descendant.Value.Name:lower()
                        break
                    elseif descendant:IsA("StringValue") and descendant.Value ~= "" then
                        local lower = descendant.Name:lower()
                        if lower:find("owner") or lower:find("player") or lower:find("name") then
                            owner = descendant.Value:lower()
                            break
                        end
                    elseif descendant:IsA("IntValue") and descendant.Value > 0 then
                        local lower = descendant.Name:lower()
                        if lower:find("user") or lower:find("owner") then
                            owner = tostring(descendant.Value)
                            break
                        end
                    end
                end
            end
            if owner then
                lookup[owner] = plot
            end
        end
        for _, player in ipairs(Players:GetPlayers()) do
            local plot = lookup[player.Name:lower()] or lookup[tostring(player.UserId)]
            if plot then
                Plot.byPlayer[player] = plot
            end
        end
    end

    function Plot.refresh()
        local now = os.clock()
        if now - Plot.last < Plot.interval then
            return
        end
        Plot.last = now
        local ran, result = pcall(Plot.rebuild)
        if not ran then
            warn("[Plot] " .. tostring(result))
        end
    end

    function Plot.origin(plot)
        if not plot then
            return nil
        end
        local marker = plot:FindFirstChild("SpawnLocation") or plot:FindFirstChild("PlotSign") or plot.PrimaryPart
        if not marker then
            for _, child in ipairs(plot:GetChildren()) do
                if child:IsA("BasePart") then
                    marker = child
                    break
                end
            end
        end
        return marker and marker.Position or nil
    end

    function Friendly.isFriendly(player)
        if not player or player == LocalPlayer then
            return true
        end
        return Friendly.manual[player.Name] == true or Friendly.auto[player] ~= nil
    end

    function Friendly.scan()
        table.clear(Friendly.auto)
        if not Settings.friendly.autoDetect then
            return
        end
        Plot.refresh()
        local team = LocalPlayer.Team
        local ownOrigin = Plot.origin(Plot.byPlayer[LocalPlayer])
        local radius = Settings.friendly.baseRadius
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if team ~= nil and player.Team == team then
                    Friendly.auto[player] = "team"
                elseif player:GetAttribute("Teammate") == true or player:GetAttribute("IsTeammate") == true then
                    Friendly.auto[player] = "attribute"
                elseif ownOrigin then
                    local otherOrigin = Plot.origin(Plot.byPlayer[player])
                    if otherOrigin and (otherOrigin - ownOrigin).Magnitude <= radius then
                        Friendly.auto[player] = "base"
                    end
                end
            end
        end
    end

    function Friendly.names()
        local names = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                names[#names + 1] = player.Name
            end
        end
        table.sort(names)
        return names
    end

    function Friendly.list()
        local names = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and Friendly.isFriendly(player) then
                names[#names + 1] = player.DisplayName
            end
        end
        return names
    end

    local Movement = {}

    function Movement.teleportBehind(targetRoot)
        local root = Character.getRoot()
        if not root or not targetRoot then
            return
        end
        local distance = Settings.autoKill.tpDistance
        local offsets = { Vector3.new(0, 0, distance), Vector3.new(0, 2, distance), Vector3.new(0, 0, distance + 2) }
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character, targetRoot.Parent }
        local chosen
        for _, offset in ipairs(offsets) do
            local goal = targetRoot.CFrame * CFrame.new(offset)
            if not workspace:Raycast(targetRoot.Position, goal.Position - targetRoot.Position, params) then
                chosen = goal
                break
            end
        end
        root.CFrame = chosen or (targetRoot.CFrame * CFrame.new(offsets[1]))
        Character.freeze()
    end

    local Esp = {}
    Esp.objects = {}

    function Esp.remove(player)
        local entry = Esp.objects[player]
        if not entry then
            return
        end
        if entry.highlight then
            entry.highlight:Destroy()
        end
        if entry.billboard then
            entry.billboard:Destroy()
        end
        Esp.objects[player] = nil
    end

    function Esp.clear()
        for player in pairs(Esp.objects) do
            Esp.remove(player)
        end
    end

    local function buildEsp(player, character, head)
        local highlight = Instance.new("Highlight")
        highlight.Adornee = character
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = character
        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.fromOffset(170, 74)
        billboard.StudsOffset = Vector3.new(0, 3.2, 0)
        billboard.AlwaysOnTop = true
        billboard.MaxDistance = 2000
        billboard.Parent = head
        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeTransparency = 0.4
        label.Font = Enum.Font.GothamSemibold
        label.TextSize = 13
        label.Text = ""
        label.Parent = billboard
        local entry = { character = character, highlight = highlight, billboard = billboard, label = label, text = "", friend = nil }
        Esp.objects[player] = entry
        return entry
    end

    function Esp.refresh(player)
        local character = player.Character
        local head = character and character:FindFirstChild("Head")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not (character and head and humanoid and root and humanoid.Health > 0) then
            Esp.remove(player)
            return
        end
        local entry = Esp.objects[player]
        if not entry or entry.character ~= character then
            Esp.remove(player)
            entry = buildEsp(player, character, head)
        end
        local friend = Friendly.isFriendly(player)
        if entry.friend ~= friend then
            entry.friend = friend
            local color = friend and Settings.esp.friendColor or Settings.esp.color
            entry.highlight.FillColor = color
            entry.highlight.OutlineColor = color
        end
        entry.highlight.FillTransparency = Settings.esp.showFill and 0.62 or 1
        entry.highlight.OutlineTransparency = Settings.esp.showOutline and 0 or 1
        local localRoot = Character.getRoot()
        local lines = {}
        if Settings.esp.showName then
            lines[#lines + 1] = (friend and "[F] " or "") .. player.DisplayName
        end
        if Settings.esp.showHealth then
            lines[#lines + 1] = string.format("HP %d", math.floor(humanoid.Health))
        end
        if Settings.esp.showDistance and localRoot then
            lines[#lines + 1] = string.format("%dm", math.floor((root.Position - localRoot.Position).Magnitude))
        end
        if Settings.esp.showSpeed then
            lines[#lines + 1] = string.format("%d spd", math.floor(root.AssemblyLinearVelocity.Magnitude))
        end
        local text = table.concat(lines, "\n")
        if entry.text ~= text then
            entry.text = text
            entry.label.Text = text
        end
    end

    function Esp.update()
        if not Settings.esp.enabled then
            if next(Esp.objects) then
                Esp.clear()
            end
            return
        end
        local seen = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                seen[player] = true
                Esp.refresh(player)
            end
        end
        for player in pairs(Esp.objects) do
            if not seen[player] then
                Esp.remove(player)
            end
        end
    end

    local Aim = { head = nil, lastScan = 0, scanInterval = 0.06 }

    local function lineOfSight(player, head)
        if not Settings.aim.wallCheck then
            return true
        end
        local root = Character.getRoot()
        if not root then
            return false
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character, player.Character }
        return workspace:Raycast(root.Position, head.Position - root.Position, params) == nil
    end

    function Aim.valid(player)
        if not player or player == LocalPlayer or not player.Parent then
            return false
        end
        local character = player.Character
        if not character then
            return false
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        return humanoid ~= nil and humanoid.Health > 0 and character:FindFirstChild("Head") ~= nil
    end

    function Aim.find(ignoreWalls)
        local mouse = UIS:GetMouseLocation()
        local fov = Settings.aim.fov
        local candidates = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer
                and not (Settings.aim.ignoreFriends and Friendly.isFriendly(player))
                and Aim.valid(player)
            then
                local head = player.Character.Head
                local screen, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local distance = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
                    if distance <= fov then
                        candidates[#candidates + 1] = { player = player, distance = distance, head = head }
                    end
                end
            end
        end
        if #candidates == 0 then
            Aim.head = nil
            return nil
        end
        table.sort(candidates, function(a, b)
            return a.distance < b.distance
        end)
        if #candidates > 5 then
            for index = #candidates, 6, -1 do
                candidates[index] = nil
            end
        end
        for _, entry in ipairs(candidates) do
            if ignoreWalls or lineOfSight(entry.player, entry.head) then
                Aim.head = entry.head
                return entry.player
            end
        end
        Aim.head = nil
        return nil
    end

    function Aim.reset()
        Aim.head = nil
    end

    function Aim.step(delta)
        if not Settings.aim.enabled or Settings.autoKill.enabled then
            return
        end
        if not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            return
        end
        if os.clock() - Aim.lastScan >= Aim.scanInterval then
            Aim.lastScan = os.clock()
            Aim.find(false)
        end
        local head = Aim.head
        if not head or not head.Parent then
            Aim.head = nil
            return
        end
        local targetRoot = head.Parent and head.Parent:FindFirstChild("HumanoidRootPart")
        local predicted = head.Position
        if targetRoot and Settings.aim.prediction > 0 then
            predicted = predicted + targetRoot.AssemblyLinearVelocity * Settings.aim.prediction
        end
        local desired = CFrame.new(Camera.CFrame.Position, predicted)
        local alpha = math.clamp(1 - math.exp(-(14 / math.max(Settings.aim.smoothness, 1)) * delta), 0.05, 1)
        Camera.CFrame = Camera.CFrame:Lerp(desired, alpha)
    end

    local AutoKill = { session = 0, busy = false, aimHead = nil }

    function AutoKill.fireAt(player)
        local head = player.Character and player.Character:FindFirstChild("Head")
        if not FireRemote or not head then
            return false
        end
        local args = Weapon.buildArgs(head)
        return pcall(function()
            FireRemote:FireServer(table.unpack(args))
        end)
    end

    function AutoKill.targets()
        local root = Character.getRoot()
        if not root then
            return {}
        end
        local list = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and not Friendly.isFriendly(player) and Aim.valid(player) then
                local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
                if targetRoot then
                    list[#list + 1] = { player = player, distance = (targetRoot.Position - root.Position).Magnitude }
                end
            end
        end
        table.sort(list, function(a, b)
            return a.distance < b.distance
        end)
        return list
    end

    function AutoKill.killTarget(player, session)
        if session ~= AutoKill.session or not Alive then
            return false
        end
        local tool = Weapon.getGun()
        if not tool then
            return false
        end
        local cooldown = Weapon.cooldown(tool)
        local deadline = os.clock() + Settings.autoKill.maxTime
        local lastPath = 0
        local lastHealth
        local stale = 0
        AutoKill.busy = true
        local ran, result = pcall(function()
            while Alive and Settings.autoKill.enabled and session == AutoKill.session and os.clock() < deadline do
                if Friendly.isFriendly(player) then
                    return
                end
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local head = character and character:FindFirstChild("Head")
                local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
                if not (humanoid and head and targetRoot) or humanoid.Health <= 0 then
                    return
                end
                local ownRoot = Character.getRoot()
                if not ownRoot then
                    return
                end
                if not tool.Parent then
                    tool = Weapon.getGun()
                    if not tool then
                        return
                    end
                end
                AutoKill.aimHead = head
                if os.clock() - lastPath > 0.3 and (targetRoot.Position - ownRoot.Position).Magnitude > Settings.autoKill.repath then
                    Movement.teleportBehind(targetRoot)
                    lastPath = os.clock()
                end
                if humanoid.Health >= (lastHealth or math.huge) then
                    stale = stale + 1
                else
                    stale = 0
                end
                lastHealth = humanoid.Health
                if stale > math.max(15, math.floor(Settings.autoKill.maxTime / cooldown)) then
                    return
                end
                local ammo = Weapon.getAmmo(tool)
                if ammo ~= nil and ammo <= 0 then
                    Weapon.reload(tool)
                    task.wait(math.max(cooldown, 0.25))
                else
                    AutoKill.fireAt(player)
                    task.wait(cooldown)
                end
            end
        end)
        AutoKill.busy = false
        AutoKill.aimHead = nil
        if not ran then
            warn("[Auto Kill] " .. tostring(result))
        end
        return true
    end

    function AutoKill.pass(session)
        if session ~= AutoKill.session or not Character.alive() or not Weapon.getGun() then
            return 0
        end
        local origin = Character.getRoot().CFrame
        local count = 0
        for _, entry in ipairs(AutoKill.targets()) do
            if not Settings.autoKill.enabled or session ~= AutoKill.session then
                break
            end
            if Aim.valid(entry.player) and not Friendly.isFriendly(entry.player) then
                AutoKill.killTarget(entry.player, session)
                count = count + 1
            end
        end
        if Settings.autoKill.returnAfterShoot and session == AutoKill.session then
            local root = Character.getRoot()
            if root then
                root.CFrame = origin
                Character.freeze()
            end
        end
        return count
    end

    function AutoKill.loop(session)
        while Alive and Settings.autoKill.enabled and session == AutoKill.session do
            local ran, count = pcall(AutoKill.pass, session)
            if not ran then
                warn("[Auto Kill] " .. tostring(count))
                task.wait(0.4)
            elseif count == 0 then
                task.wait(0.3)
            end
            if not Settings.autoKill.enabled or session ~= AutoKill.session then
                break
            end
            task.wait(Settings.autoKill.roundDelay)
        end
        AutoKill.aimHead = nil
    end

    function AutoKill.start()
        AutoKill.session = AutoKill.session + 1
        spawnLoop(AutoKill.loop, AutoKill.session)
    end

    function AutoKill.setEnabled(state)
        Settings.autoKill.enabled = state
        StatePanel.kill(state)
        if state then
            if not FireRemote then
                Weapon.resolveRemotes()
            end
            Weapon.installHook()
            if not Weapon.getGun() then
                notify("Auto Kill", "Keine Waffe ausgerüstet")
            end
            AutoKill.start()
        else
            AutoKill.session = AutoKill.session + 1
            AutoKill.aimHead = nil
        end
    end

    function AutoKill.testNearest()
        local target = Aim.find(true)
        if not target then
            notify("Auto Kill", "Kein Ziel im FOV")
            return
        end
        if not Weapon.getGun() then
            notify("Auto Kill", "Keine Waffe ausgerüstet")
            return
        end
        spawnLoop(AutoKill.killTarget, target, AutoKill.session)
        notify("Auto Kill", "Angriff auf " .. target.Name)
    end

    Dodge = { bullets = {}, count = 0, last = 0 }

    local function trackBullet(part)
        if not part:IsA("BasePart") or part.Anchored then
            return
        end
        if Dodge.bullets[part] then
            return
        end
        local size = part.Size
        if math.max(size.X, size.Y, size.Z) > 5 then
            return
        end
        local character = LocalPlayer.Character
        if character and part:IsDescendantOf(character) then
            return
        end
        if Dodge.count > 350 then
            table.clear(Dodge.bullets)
            Dodge.count = 0
        end
        Dodge.bullets[part] = true
        Dodge.count = Dodge.count + 1
    end

    bind(workspace.DescendantAdded, trackBullet)

    function Dodge.step()
        if not Settings.dodge.enabled or AutoKill.busy or Character.seated() then
            return
        end
        local root = Character.getRoot()
        if not root or os.clock() - Dodge.last < Settings.dodge.cooldown then
            return
        end
        local origin = root.Position
        for part in pairs(Dodge.bullets) do
            if not part.Parent then
                Dodge.bullets[part] = nil
                Dodge.count = math.max(0, Dodge.count - 1)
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
                                local direction = velocity.Unit:Cross(Vector3.y)
                                if direction.Magnitude < 0.15 then
                                    direction = Vector3.x
                                end
                                direction = direction.Unit
                                local sideOffset = miss:Dot(direction)
                                local side
                                if math.abs(sideOffset) > 0.6 then
                                    side = sideOffset > 0 and 1 or -1
                                else
                                    side = math.random() < 0.5 and -1 or 1
                                end
                                local goal = origin + direction * (side * Settings.dodge.distance)
                                root.CFrame = CFrame.new(Vector3.new(goal.X, origin.Y, goal.Z)) * (root.CFrame - origin)
                                Character.freeze()
                                Dodge.last = os.clock()
                                Dodge.bullets[part] = nil
                                Dodge.count = math.max(0, Dodge.count - 1)
                                break
                            end
                        end
                    end
                end
            end
        end
    end

    function Dodge.setEnabled(state)
        Settings.dodge.enabled = state
        StatePanel.dodge(state)
        if not state then
            table.clear(Dodge.bullets)
            Dodge.count = 0
        end
    end

    local Cash = { running = false, pads = {}, lastPadScan = 0 }

    function Cash.refreshPads()
        if os.clock() - Cash.lastPadScan < 5 then
            return
        end
        Cash.lastPadScan = os.clock()
        table.clear(Cash.pads)
        local folder = plotFolder()
        if not folder then
            return
        end
        local ran = pcall(function()
            for _, descendant in ipairs(folder:GetDescendants()) do
                if descendant:IsA("BasePart") and descendant.Name == "CollectPad" then
                    Cash.pads[#Cash.pads + 1] = descendant
                end
            end
        end)
        if not ran then
            Cash.lastPadScan = 0
        end
    end

    function Cash.nearest()
        local root = Character.getRoot()
        if not root then
            return nil
        end
        Cash.refreshPads()
        local ownPlot = Settings.cash.ownPlotOnly and Plot.byPlayer[LocalPlayer] or nil
        local best, bestDistance
        for _, pad in ipairs(Cash.pads) do
            if pad.Parent and (not ownPlot or pad:IsDescendantOf(ownPlot)) then
                local distance = (pad.Position - root.Position).Magnitude
                if not bestDistance or distance < bestDistance then
                    best, bestDistance = pad, distance
                end
            end
        end
        return best
    end

    function Cash.collect()
        if Cash.running or not Alive then
            return
        end
        local root = Character.getRoot()
        local character = LocalPlayer.Character
        if not root or not character or not Character.getHumanoid() then
            return
        end
        local pad = Cash.nearest()
        if not pad then
            return
        end
        Cash.running = true
        Plot.refresh()
        local origin = root.CFrame
        local restored = {}
        for _, descendant in ipairs(character:GetChildren()) do
            if descendant:IsA("BasePart") then
                restored[descendant] = descendant.Transparency
                descendant.Transparency = 1
            end
        end
        root.CFrame = pad.CFrame + Vector3.new(0, 2, 0)
        Character.freeze()
        task.wait(0.25)
        for _ = 1, 2 do
            if firetouchinterest then
                pcall(function()
                    firetouchinterest(root, pad, 0)
                    firetouchinterest(root, pad, 1)
                end)
            end
            local prompt = pad:FindFirstChildOfClass("ProximityPrompt")
                or (pad.Parent and pad.Parent:FindFirstChildOfClass("ProximityPrompt"))
            if prompt and fireproximityprompt then
                pcall(fireproximityprompt, prompt)
            end
            task.wait(0.12)
        end
        task.wait(0.15)
        root.CFrame = origin
        Character.freeze()
        for object, transparency in pairs(restored) do
            if object and object.Parent then
                object.Transparency = transparency
            end
        end
        Cash.running = false
    end

    local Visuals = { snapshot = nil, hidden = {}, materials = {} }

    function Visuals.capture()
        if Visuals.snapshot then
            return
        end
        Visuals.snapshot = {
            Brightness = Lighting.Brightness,
            ClockTime = Lighting.ClockTime,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            GlobalShadows = Lighting.GlobalShadows,
            FogStart = Lighting.FogStart,
            FogEnd = Lighting.FogEnd,
        }
    end

    function Visuals.restore()
        local snapshot = Visuals.snapshot
        if not snapshot then
            return
        end
        for key, value in pairs(snapshot) do
            Lighting[key] = value
        end
        Visuals.snapshot = nil
    end

    function Visuals.applyLighting()
        if not Settings.visuals.fullbright and not Settings.visuals.noFog then
            Visuals.restore()
        else
            Visuals.capture()
            if Settings.visuals.fullbright then
                Lighting.Brightness = 3
                Lighting.ClockTime = 14
                Lighting.Ambient = Color3.fromRGB(185, 185, 185)
                Lighting.OutdoorAmbient = Color3.fromRGB(185, 185, 185)
                Lighting.GlobalShadows = false
            end
            if Settings.visuals.noFog then
                Lighting.FogStart = 100000
                Lighting.FogEnd = 100000
            end
        end
        Camera.FieldOfView = Settings.visuals.cameraFov
    end

    function Visuals.fpsBoost(state)
        if state then
            Lighting.GlobalShadows = false
            for _, descendant in ipairs(workspace:GetDescendants()) do
                if descendant:IsA("ParticleEmitter") or descendant:IsA("Smoke") or descendant:IsA("Fire") or descendant:IsA("Sparkles") then
                    descendant.Enabled = false
                    Visuals.hidden[#Visuals.hidden + 1] = descendant
                elseif descendant:IsA("BasePart") and (descendant.Material == Enum.Material.Neon or descendant.Material == Enum.Material.Glass) then
                    Visuals.materials[descendant] = descendant.Material
                    descendant.Material = Enum.Material.SmoothPlastic
                end
            end
        else
            for _, object in ipairs(Visuals.hidden) do
                if object and object.Parent then
                    object.Enabled = true
                end
            end
            for object, material in pairs(Visuals.materials) do
                if object and object.Parent then
                    object.Material = material
                end
            end
            table.clear(Visuals.hidden)
            table.clear(Visuals.materials)
        end
    end

    function Visuals.grass(state)
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.Decoration = not state
        end
    end

    local Server = {}

    function Server.rejoin()
        attempt(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end

    local Spectate = {}

    function Spectate.start(name)
        local player = Players:FindFirstChild(name)
        local humanoid = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid then
            notify("Spectate", "Spieler nicht gefunden")
            return
        end
        State.spectating = true
        State.targetPlayer = player.Name
        Camera.CameraSubject = humanoid
        notify("Spectate", "Beobachte " .. player.DisplayName)
    end

    function Spectate.stop()
        State.spectating = false
        local humanoid = Character.getHumanoid()
        if humanoid then
            Camera.CameraSubject = humanoid
        end
    end

    local function clickTeleport()
        local root = Character.getRoot()
        if not root then
            return
        end
        local mouse = UIS:GetMouseLocation()
        local ray = Camera:ViewportPointToRay(mouse.X, mouse.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character }
        local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
        if result then
            root.CFrame = CFrame.new(result.Position + Vector3.new(0, 4, 0))
            Character.freeze()
        end
    end

    local function teleportToPlayer(name)
        local target = Players:FindFirstChild(name)
        local root = Character.getRoot()
        local targetRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if not root or not targetRoot then
            notify("Teleport", "Spieler nicht erreichbar")
            return
        end
        root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
        Character.freeze()
    end

    local function teleportToPad()
        local root = Character.getRoot()
        Cash.lastPadScan = 0
        Cash.refreshPads()
        local pad = Cash.nearest() or Cash.pads[1]
        if not root or not pad then
            notify("Teleport", "Kein CollectPad gefunden")
            return
        end
        root.CFrame = pad.CFrame + Vector3.new(0, 3, 0)
        Character.freeze()
    end

    local StatusGui
    local KillDot
    local DodgeDot

    function StatePanel.build()
        StatusGui = Instance.new("ScreenGui")
        StatusGui.Name = "MilitaryHubStatus"
        StatusGui.ResetOnSpawn = false
        StatusGui.IgnoreGuiInset = true
        StatusGui.DisplayOrder = 60
        StatusGui.Parent = PlayerGui
        local holder = Instance.new("Frame")
        holder.AnchorPoint = Vector2.new(0.5, 0)
        holder.Position = UDim2.new(0.5, 0, 0, 12)
        holder.AutomaticSize = Enum.AutomaticSize.X
        holder.Size = UDim2.fromOffset(0, 22)
        holder.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
        holder.BackgroundTransparency = 0.25
        holder.BorderSizePixel = 0
        holder.Parent = StatusGui
        Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)
        local padding = Instance.new("UIPadding", holder)
        padding.PaddingLeft = UDim.new(0, 8)
        padding.PaddingRight = UDim.new(0, 8)
        padding.PaddingTop = UDim.new(0, 5)
        padding.PaddingBottom = UDim.new(0, 5)
        local layout = Instance.new("UIListLayout", holder)
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        layout.Padding = UDim.new(0, 6)
        local function entry(color, text)
            local row = Instance.new("Frame")
            row.AutomaticSize = Enum.AutomaticSize.X
            row.Size = UDim2.fromOffset(0, 12)
            row.BackgroundTransparency = 1
            row.Parent = holder
            local rowLayout = Instance.new("UIListLayout", row)
            rowLayout.FillDirection = Enum.FillDirection.Horizontal
            rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            rowLayout.Padding = UDim.new(0, 4)
            local dot = Instance.new("Frame")
            dot.Size = UDim2.fromOffset(8, 8)
            dot.BackgroundColor3 = color
            dot.BackgroundTransparency = 0.85
            dot.BorderSizePixel = 0
            dot.Parent = row
            Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
            local label = Instance.new("TextLabel")
            label.AutomaticSize = Enum.AutomaticSize.X
            label.Size = UDim2.fromOffset(0, 12)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.GothamMedium
            label.TextSize = 11
            label.TextColor3 = color
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Text = text
            label.Parent = row
            return dot
        end
        KillDot = entry(Color3.fromRGB(255, 90, 90), "AUTO KILL")
        DodgeDot = entry(Color3.fromRGB(90, 220, 255), "DODGE")
    end

    function StatePanel.kill(state)
        if KillDot then
            KillDot.BackgroundTransparency = state and 0.1 or 0.85
        end
    end

    function StatePanel.dodge(state)
        if DodgeDot then
            DodgeDot.BackgroundTransparency = state and 0.1 or 0.85
        end
    end

    StatePanel.build()

    attempt(function()
        FovCircle = Drawing.new("Circle")
        FovCircle.Thickness = 1
        FovCircle.NumSides = 48
        FovCircle.Filled = false
        FovCircle.Color = Color3.fromRGB(255, 255, 255)
        FovCircle.Transparency = 0.75
        FovCircle.Visible = false
    end)

    local function toggle(tab, name, flag, value, callback)
        return tab:CreateToggle({ name = name, flag = flag, value = value, callback = callback })
    end

    local function slider(tab, name, flag, range, increment, value, callback)
        return tab:CreateSlider({ name = name, flag = flag, range = range, increment = increment, value = value, callback = callback })
    end

    local function button(tab, name, callback)
        return tab:CreateButton({ name = name, callback = callback })
    end

    local function loadRemote(url, label)
        local ran = attempt(function()
            loadstring(game:HttpGet(url))()
        end)
        notify("Military Hub", label .. (ran and " geladen" or " fehlgeschlagen"))
    end

    button(MainTab, "Invisible laden", function()
        loadRemote("https://gistpad.com/raw/invisible-by-coolstudios", "Invisible")
    end)
    button(MainTab, "Fly2 laden", function()
        loadRemote("https://gistpad.com/raw/fly2-by-coolstudios", "Fly2")
    end)
    button(MainTab, "Beides laden", function()
        loadRemote("https://gistpad.com/raw/invisible-by-coolstudios", "Invisible")
        task.wait(0.5)
        loadRemote("https://gistpad.com/raw/fly2-by-coolstudios", "Fly2")
    end)

    toggle(EspTab, "ESP aktiv", "EspActive", Settings.esp.enabled, function(value)
        Settings.esp.enabled = value
    end)
    toggle(EspTab, "Name", "EspName", Settings.esp.showName, function(value)
        Settings.esp.showName = value
    end)
    toggle(EspTab, "Health", "EspHealth", Settings.esp.showHealth, function(value)
        Settings.esp.showHealth = value
    end)
    toggle(EspTab, "Distance", "EspDistance", Settings.esp.showDistance, function(value)
        Settings.esp.showDistance = value
    end)
    toggle(EspTab, "Speed", "EspSpeed", Settings.esp.showSpeed, function(value)
        Settings.esp.showSpeed = value
    end)
    toggle(EspTab, "Outline", "EspOutline", Settings.esp.showOutline, function(value)
        Settings.esp.showOutline = value
    end)
    toggle(EspTab, "Fill", "EspFill", Settings.esp.showFill, function(value)
        Settings.esp.showFill = value
    end)
    EspTab:CreateColorPicker({ name = "Farbe", flag = "EspColor", value = Settings.esp.color, callback = function(value)
        Settings.esp.color = value
        Esp.clear()
    end })
    EspTab:CreateColorPicker({ name = "Friendly Farbe", flag = "EspFriendColor", value = Settings.esp.friendColor, callback = function(value)
        Settings.esp.friendColor = value
        Esp.clear()
    end })
    button(EspTab, "Cash-Pads markieren", function()
        Cash.lastPadScan = 0
        Cash.refreshPads()
        local count = 0
        for _, pad in ipairs(Cash.pads) do
            if pad.Parent and not pad:FindFirstChild("MilitaryHubPad") then
                local highlight = Instance.new("Highlight")
                highlight.Name = "MilitaryHubPad"
                highlight.FillColor = Color3.fromRGB(0, 255, 120)
                highlight.OutlineColor = Color3.fromRGB(0, 255, 120)
                highlight.FillTransparency = 0.5
                highlight.Adornee = pad
                highlight.Parent = pad
                count = count + 1
            end
        end
        notify("Cash", string.format("%d Pads markiert", count))
    end)

    toggle(AimTab, "Aimbot (Rechtsklick)", "Aimbot", Settings.aim.enabled, function(value)
        Settings.aim.enabled = value
        Aim.reset()
    end)
    toggle(AimTab, "Wall Check", "AimWallCheck", Settings.aim.wallCheck, function(value)
        Settings.aim.wallCheck = value
    end)
    toggle(AimTab, "Friendly ignorieren", "AimIgnoreFriends", Settings.aim.ignoreFriends, function(value)
        Settings.aim.ignoreFriends = value
    end)
    slider(AimTab, "FOV", "AimFov", { 40, 500 }, 5, Settings.aim.fov, function(value)
        Settings.aim.fov = value
    end)
    slider(AimTab, "Smoothness", "AimSmoothness", { 1, 10 }, 1, Settings.aim.smoothness, function(value)
        Settings.aim.smoothness = value
    end)
    slider(AimTab, "Prediction", "AimPrediction", { 0, 0.2 }, 0.01, Settings.aim.prediction, function(value)
        Settings.aim.prediction = value
    end)

    FriendlyDropdown = FriendlyTab:CreateDropdown({
        name = "Manuelle Freunde",
        flag = "FriendlyManual",
        options = Friendly.names(),
        multiSelect = true,
        callback = function(selected)
            table.clear(Friendly.manual)
            for _, name in ipairs(selected or {}) do
                Friendly.manual[name] = true
            end
        end,
    })

    toggle(FriendlyTab, "Teammate automatisch erkennen", "FriendlyAuto", Settings.friendly.autoDetect, function(value)
        Settings.friendly.autoDetect = value
        Friendly.scan()
    end)
    slider(FriendlyTab, "Base-Radius (Studs)", "FriendlyRadius", { 30, 300 }, 5, Settings.friendly.baseRadius, function(value)
        Settings.friendly.baseRadius = value
    end)
    toggle(FriendlyTab, "Aimbot & Auto Kill ignorieren Freunde", "FriendlyBlock", Settings.friendly.blockAim, function(value)
        Settings.friendly.blockAim = value
        Settings.aim.ignoreFriends = value
    end)
    button(FriendlyTab, "Freunde aktualisieren", function()
        local names = Friendly.names()
        pcall(function()
            FriendlyDropdown:Refresh(names)
        end)
        Plot.last = 0
        Friendly.scan()
        notify("Friendly", string.format("%d Spieler geladen", #names))
    end)
    button(FriendlyTab, "Liste leeren", function()
        table.clear(Friendly.manual)
        table.clear(Friendly.auto)
        pcall(function()
            FriendlyDropdown:Refresh(Friendly.names(), {})
        end)
        notify("Friendly", "Liste geleert")
    end)
    button(FriendlyTab, "Teammates anzeigen", function()
        local names = Friendly.list()
        notify("Friendly", #names > 0 and table.concat(names, ", ") or "Keine Teammates erkannt")
    end)
    button(FriendlyTab, "Jetzt neu scannen", function()
        Plot.last = 0
        Friendly.scan()
        notify("Friendly", string.format("%d Teammates erkannt", #Friendly.list()))
    end)

    toggle(AutoKillTab, "Auto Kill Loop (Taste K)", "AutoKillLoop", Settings.autoKill.enabled, function(value)
        AutoKill.setEnabled(value)
    end)
    toggle(AutoKillTab, "Nach Runde zurück", "AutoKillReturn", Settings.autoKill.returnAfterShoot, function(value)
        Settings.autoKill.returnAfterShoot = value
    end)
    toggle(AutoKillTab, "Instance spoofen", "AutoKillInstance", Settings.autoKill.spoofInstance, function(value)
        Settings.autoKill.spoofInstance = value
    end)
    slider(AutoKillTab, "TP Distanz", "AutoKillTpDistance", { 1, 10 }, 0.5, Settings.autoKill.tpDistance, function(value)
        Settings.autoKill.tpDistance = value
    end)
    slider(AutoKillTab, "Nachziehen ab Distanz", "AutoKillRepath", { 2, 40 }, 1, Settings.autoKill.repath, function(value)
        Settings.autoKill.repath = value
    end)
    slider(AutoKillTab, "Max Zeit pro Ziel", "AutoKillMaxTime", { 3, 30 }, 1, Settings.autoKill.maxTime, function(value)
        Settings.autoKill.maxTime = value
    end)
    slider(AutoKillTab, "Runden-Pause", "AutoKillRoundDelay", { 0.1, 3 }, 0.1, Settings.autoKill.roundDelay, function(value)
        Settings.autoKill.roundDelay = value
    end)
    AutoKillTab:CreateInput({
        name = "Waffe (leer = ausgerüstet)",
        flag = "AutoKillWeapon",
        placeholder = "Sniper",
        removeTextAfterFocusLost = false,
        callback = function(value)
            Settings.autoKill.weapon = value
        end,
    })
    button(AutoKillTab, "Angriff testen", function()
        AutoKill.testNearest()
    end)
    button(AutoKillTab, "Fire-Call-Format anzeigen", function()
        if not Template then
            notify("Auto Kill", "Noch kein Call, einmal manuell schießen")
            return
        end
        local parts = {}
        for index = 1, Template.n do
            local value = Template[index]
            if typeof(value) == "Instance" then
                parts[index] = value:GetFullName()
            else
                parts[index] = tostring(value)
            end
        end
        notify("Auto Kill", table.concat(parts, "  |  "), 6)
    end)
    button(AutoKillTab, "Fire Remote neu suchen", function()
        FireRemote = nil
        ReloadRemote = nil
        Weapon.resolveRemotes()
        if FireRemote then
            Weapon.installHook()
            notify("Auto Kill", FireRemote:GetFullName())
        else
            notify("Auto Kill", "Kein Fire-Remote gefunden")
        end
    end)

    toggle(DodgeTab, "Bullet Dodge (Taste J)", "DodgeEnabled", Settings.dodge.enabled, function(value)
        Dodge.setEnabled(value)
    end)
    slider(DodgeTab, "Trefferradius", "DodgeRadius", { 3, 20 }, 0.5, Settings.dodge.radius, function(value)
        Settings.dodge.radius = value
    end)
    slider(DodgeTab, "Ausweichdistanz", "DodgeDistance", { 3, 25 }, 0.5, Settings.dodge.distance, function(value)
        Settings.dodge.distance = value
    end)
    slider(DodgeTab, "Scan-Radius", "DodgeScan", { 20, 150 }, 5, Settings.dodge.scan, function(value)
        Settings.dodge.scan = value
    end)
    slider(DodgeTab, "Cooldown", "DodgeCooldown", { 0.1, 1 }, 0.02, Settings.dodge.cooldown, function(value)
        Settings.dodge.cooldown = value
    end)
    slider(DodgeTab, "Min Geschwindigkeit", "DodgeMinSpeed", { 30, 300 }, 5, Settings.dodge.minSpeed, function(value)
        Settings.dodge.minSpeed = value
    end)

    slider(MovementTab, "WalkSpeed", "WalkSpeed", { 16, 300 }, 1, Settings.movement.walkSpeed, function(value)
        Settings.movement.walkSpeed = value
        Character.applyMovement()
    end)
    slider(MovementTab, "JumpPower", "JumpPower", { 50, 300 }, 1, Settings.movement.jumpPower, function(value)
        Settings.movement.jumpPower = value
        Character.applyMovement()
    end)
    toggle(MovementTab, "Noclip (Taste N)", "NoclipToggle", Settings.movement.noclip, function(value)
        Settings.movement.noclip = value
    end)
    toggle(MovementTab, "Infinite Jump", "InfiniteJump", Settings.movement.infiniteJump, function(value)
        Settings.movement.infiniteJump = value
    end)
    button(MovementTab, "Movement zurücksetzen", function()
        Settings.movement.walkSpeed = Defaults.movement.walkSpeed
        Settings.movement.jumpPower = Defaults.movement.jumpPower
        Character.applyMovement()
        notify("Movement", "Zurückgesetzt")
    end)

    TeleportDropdown = TeleportTab:CreateDropdown({
        name = "Spieler",
        flag = "TeleportPlayer",
        options = Friendly.names(),
        multiSelect = false,
        callback = function(selected)
            State.targetPlayer = type(selected) == "table" and selected[1] or selected
        end,
    })
    button(TeleportTab, "Zu Spieler teleportieren", function()
        local selected = State.targetPlayer
        pcall(function()
            local fetched = TeleportDropdown:GetValue()
            if fetched then
                selected = type(fetched) == "table" and fetched[1] or fetched
            end
        end)
        if selected then
            teleportToPlayer(selected)
        else
            notify("Teleport", "Kein Spieler gewählt")
        end
    end)
    button(TeleportTab, "Zum nächsten Cash-Pad", teleportToPad)
    toggle(TeleportTab, "Click-TP (Taste T)", "ClickTp", Settings.misc.clickTp, function(value)
        Settings.misc.clickTp = value
    end)

    SpectateDropdown = TeleportTab:CreateDropdown({
        name = "Spectate Spieler",
        flag = "SpectatePlayer",
        options = Friendly.names(),
        multiSelect = false,
        callback = function() end,
    })
    button(TeleportTab, "Spectate starten", function()
        local selected
        pcall(function()
            selected = SpectateDropdown:GetValue()
        end)
        local name = type(selected) == "table" and selected[1] or selected
        if name then
            Spectate.start(name)
        else
            notify("Spectate", "Kein Spieler gewählt")
        end
    end)
    button(TeleportTab, "Spectate stoppen", function()
        Spectate.stop()
        notify("Spectate", "Gestoppt")
    end)

    toggle(CashTab, "Auto Cash", "AutoCash", Settings.cash.enabled, function(value)
        Settings.cash.enabled = value
    end)
    slider(CashTab, "Cash Delay", "CashDelay", { 0.5, 5 }, 0.5, Settings.cash.delay, function(value)
        Settings.cash.delay = value
    end)
    toggle(CashTab, "Nur eigene Base", "CashOwnPlot", Settings.cash.ownPlotOnly, function(value)
        Settings.cash.ownPlotOnly = value
    end)
    button(CashTab, "Jetzt sammeln", function()
        spawnLoop(Cash.collect)
    end)
    button(CashTab, "Pads zählen", function()
        Cash.lastPadScan = 0
        Cash.refreshPads()
        notify("Cash", string.format("%d CollectPads gefunden", #Cash.pads))
    end)

    toggle(VisualsTab, "Fullbright", "Fullbright", Settings.visuals.fullbright, function(value)
        Settings.visuals.fullbright = value
        Visuals.applyLighting()
    end)
    toggle(VisualsTab, "Nebel entfernen", "NoFog", Settings.visuals.noFog, function(value)
        Settings.visuals.noFog = value
        Visuals.applyLighting()
    end)
    toggle(VisualsTab, "FPS Boost", "FpsBoost", Settings.visuals.fpsBoost, function(value)
        Settings.visuals.fpsBoost = value
        Visuals.fpsBoost(value)
    end)
    toggle(VisualsTab, "Grass entfernen", "RemoveGrass", Settings.visuals.removeGrass, function(value)
        Settings.visuals.removeGrass = value
        Visuals.grass(value)
    end)
    slider(VisualsTab, "Kamera FOV", "CameraFov", { 50, 120 }, 1, Settings.visuals.cameraFov, function(value)
        Settings.visuals.cameraFov = value
        Camera.FieldOfView = value
    end)

    toggle(ServerTab, "Auto Rejoin", "AutoRejoin", Settings.misc.autoRejoin, function(value)
        Settings.misc.autoRejoin = value
    end)
    button(ServerTab, "Rejoin", function()
        Server.rejoin()
    end)
    button(ServerTab, "Spielerzahl anzeigen", function()
        notify("Server", string.format("%d Spieler im Server", #Players:GetPlayers()))
    end)

    toggle(MiscTab, "Anti-AFK", "AntiAfk", Settings.misc.antiAfk, function(value)
        Settings.misc.antiAfk = value
    end)
    toggle(MiscTab, "Auto Prompt", "AutoPrompt", Settings.misc.autoPrompt, function(value)
        Settings.misc.autoPrompt = value
    end)
    button(MiscTab, "Status-Panel synchronisieren", function()
        StatePanel.kill(Settings.autoKill.enabled)
        StatePanel.dodge(Settings.dodge.enabled)
        notify("Misc", "Panel synchronisiert")
    end)

    local function shutdown()
        Alive = false
        Settings.autoKill.enabled = false
        Settings.dodge.enabled = false
        AutoKill.session = AutoKill.session + 1
        AutoKill.aimHead = nil
        table.clear(Dodge.bullets)
        Dodge.count = 0
        Esp.clear()
        Visuals.fpsBoost(false)
        Visuals.grass(false)
        Visuals.restore()
        Camera.FieldOfView = State.oldFov
        Spectate.stop()
        pcall(function()
            RunService:UnbindFromRenderStep("MilitaryHubCamera")
        end)
        if FovCircle then
            pcall(function()
                FovCircle:Remove()
            end)
            FovCircle = nil
        end
        if StatusGui then
            pcall(function()
                StatusGui:Destroy()
            end)
            StatusGui = nil
        end
        disconnectAll()
        table.clear(noclipParts)
        pcall(function()
            Window:Unload()
        end)
    end

    button(MiscTab, "Unload", shutdown)

    -- Vorab-Deklarationen für den RenderLoop
    local noclipParts = {}
    local promptCache = {}
    local promptCacheStamp = 0

    local function registerNoclip(character)
        table.clear(noclipParts)
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                noclipParts[part] = true
            end
        end
    end

    local function refreshPromptCache()
        table.clear(promptCache)
        local folder = plotFolder()
        if not folder then
            return
        end
        pcall(function()
            for _, descendant in ipairs(folder:GetDescendants()) do
                if descendant:IsA("ProximityPrompt") and descendant.Enabled then
                    promptCache[#promptCache + 1] = descendant
                end
            end
        end)
    end

    local accumulators = { esp = 0, noclip = 0, cash = 0, prompt = 0, friendly = 0, promptCache = 0 }

    bind(RunService.RenderStepped, function(delta)
        if not Alive then
            return
        end

        accumulators.esp = accumulators.esp + delta
        accumulators.noclip = accumulators.noclip + delta
        accumulators.cash = accumulators.cash + delta
        accumulators.prompt = accumulators.prompt + delta
        accumulators.friendly = accumulators.friendly + delta
        accumulators.promptCache = accumulators.promptCache + delta

        if Settings.movement.noclip and accumulators.noclip >= 0.2 then
            accumulators.noclip = 0
            for part in pairs(noclipParts) do
                if part.Parent then
                    if part.CanCollide then
                        part.CanCollide = false
                    end
                else
                    noclipParts[part] = nil
                end
            end
        end

        if accumulators.esp >= 0.2 then
            accumulators.esp = 0
            local ran, result = pcall(Esp.update)
            if not ran then
                warn("[ESP] " .. tostring(result))
            end
        end

        if accumulators.friendly >= 2 then
            accumulators.friendly = 0
            local ran, result = pcall(Friendly.scan)
            if not ran then
                warn("[Friendly] " .. tostring(result))
            end
            if State.spectating then
                local target = State.targetPlayer and Players:FindFirstChild(State.targetPlayer)
                local humanoid = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    Camera.CameraSubject = humanoid
                else
                    Spectate.stop()
                end
            end
        end

        if FovCircle then
            FovCircle.Visible = Settings.aim.enabled
            if Settings.aim.enabled then
                local mouse = UIS:GetMouseLocation()
                FovCircle.Position = Vector2.new(mouse.X, mouse.Y)
                FovCircle.Radius = Settings.aim.fov
            end
        end

        Aim.step(delta)
        Dodge.step()

        if Settings.cash.enabled and not Cash.running and accumulators.cash >= Settings.cash.delay then
            accumulators.cash = 0
            spawnLoop(Cash.collect)
        end

        if Settings.misc.autoPrompt and accumulators.prompt >= 0.6 then
            accumulators.prompt = 0
            if accumulators.promptCache >= 1.5 then
                accumulators.promptCache = 0
                refreshPromptCache()
            end
            local root = Character.getRoot()
            if root then
                for _, prompt in ipairs(promptCache) do
                    if prompt.Parent and prompt.Enabled then
                        local anchor = prompt.Parent
                        if anchor:IsA("BasePart") and (anchor.Position - root.Position).Magnitude <= prompt.MaxActivationDistance then
                            pcall(fireproximityprompt, prompt)
                        end
                    end
                end
            end
        end
    end)

    pcall(function()
        RunService:UnbindFromRenderStep("MilitaryHubCamera")
        RunService:BindToRenderStep("MilitaryHubCamera", Enum.RenderPriority.Camera.Value + 8, function()
            local head = AutoKill.aimHead
            if Alive and head and head.Parent and Camera then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
            end
        end)
    end)

    bind(UIS.JumpRequest, function()
        if not Settings.movement.infiniteJump then
            return
        end
        local humanoid = Character.getHumanoid()
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)

    bind(UIS.InputBegan, function(input, processed)
        if processed or not Alive then
            return
        end
        local key = input.KeyCode
        if key == Settings.keys.noclip then
            Settings.movement.noclip = not Settings.movement.noclip
            notify("Movement", Settings.movement.noclip and "Noclip AN" or "Noclip AUS")
        elseif key == Settings.keys.clickTp and Settings.misc.clickTp then
            clickTeleport()
        elseif key == Settings.keys.autoKill then
            AutoKill.setEnabled(not Settings.autoKill.enabled)
        elseif key == Settings.keys.dodge then
            Dodge.setEnabled(not Settings.dodge.enabled)
        end
    end)

    bind(LocalPlayer.Idled, function()
        if not Settings.misc.antiAfk then
            return
        end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end)

    bind(LocalPlayer.CharacterAdded, function(character)
        Aim.reset()
        AutoKill.aimHead = nil
        registerNoclip(character)
        task.wait(0.6)
        Character.applyMovement()
        Visuals.applyLighting()
        Plot.last = 0
        Friendly.scan()
        if Settings.autoKill.enabled then
            AutoKill.start()
        end
    end)

    bind(LocalPlayer.CharacterRemoving, function()
        Aim.reset()
        AutoKill.aimHead = nil
        table.clear(noclipParts)
        Esp.clear()
    end)

    bind(Players.PlayerAdded, function()
        task.wait(0.5)
        Plot.last = 0
        Friendly.scan()
    end)

    bind(Players.PlayerRemoving, function(player)
        Esp.remove(player)
        Friendly.manual[player.Name] = nil
        Friendly.auto[player] = nil
        Plot.byPlayer[player] = nil
        if State.targetPlayer == player.Name and State.spectating then
            Spectate.stop()
        end
    end)

    bind(GuiService.ErrorMessageChanged, function(message)
        if Settings.misc.autoRejoin and message and message ~= "" then
            task.wait(2)
            Server.rejoin()
        end
    end)

    local currentCharacter = LocalPlayer.Character
    if currentCharacter then
        registerNoclip(currentCharacter)
    end

    Weapon.installHook()
    Plot.last = 0
    Friendly.scan()

    task.wait(0.2)
    Character.applyMovement()
    Visuals.applyLighting()

    notify("Military Hub", "v" .. VERSION .. " geladen", 4)
    notify("Friendly", string.format("%d Teammates erkannt", #Friendly.list()), 4)
end)

if not ok then
    warn("[Military Hub] Fehler: " .. tostring(err))
end