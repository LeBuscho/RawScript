local ok, err = pcall(function()
    if not game:IsLoaded() then game.Loaded:Wait() end
    repeat task.wait() until game.Players.LocalPlayer

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local TeleportService = game:GetService("TeleportService")
    local Lighting = game:GetService("Lighting")
    local VirtualUser = game:GetService("VirtualUser")
    local LocalPlayer = Players.LocalPlayer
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

    local Main = Window:CreateTab({ name = "Main" })
    local EspTab = Window:CreateTab({ name = "ESP" })
    local AimTab = Window:CreateTab({ name = "Aimbot" })
    local MoveTab = Window:CreateTab({ name = "Movement" })
    local TpTab = Window:CreateTab({ name = "Teleport" })
    local CashTab = Window:CreateTab({ name = "Cash" })
    local MiscTab = Window:CreateTab({ name = "Misc" })

    local Config = {
        espEnabled = false,
        espNames = true,
        espHealth = true,
        espDistance = true,
        espSpeed = true,
        espOutline = true,
        espFill = true,
        espColor = Color3.fromRGB(255, 0, 0),
        aimbot = false,
        aimFov = 120,
        aimWallCheck = true,
        noclip = false,
        infJump = false,
        walkSpeed = 16,
        jumpPower = 50,
        autoCash = false,
        cashDelay = 1,
        fullbright = false,
        noFog = false,
        antiAfk = false,
        autoPrompt = false,
    }

    local espObjects = {}
    local friendList = {}
    local running = true
    local friendlyDropdown = nil
    local tpDropdown = nil
    local collecting = false

    local lightingBackup = nil

    local function notify(t, c)
        pcall(function() Window:Notify({ title = t, content = c, duration = 3 }) end)
    end

    local function getRoot()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getHumanoid()
        local c = LocalPlayer.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end

    local function isFriend(plr)
        return friendList[plr.Name] == true
    end

    local function canSee(target)
        if not Config.aimWallCheck then return true end
        local root = getRoot()
        local head = target.Character and target.Character:FindFirstChild("Head")
        if not root or not head then return false end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {LocalPlayer.Character, target.Character}
        local result = workspace:Raycast(root.Position, (head.Position - root.Position), params)
        return result == nil
    end

    local function getTargetInFov()
        local closest, dist = nil, Config.aimFov
        local mouse = UserInputService:GetMouseLocation()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and not isFriend(plr) and plr.Character then
                local head = plr.Character:FindFirstChild("Head")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if head and hum and hum.Health > 0 and canSee(plr) then
                    local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local d = (Vector2.new(pos.X, pos.Y) - mouse).Magnitude
                        if d < dist then
                            closest = plr
                            dist = d
                        end
                    end
                end
            end
        end
        return closest
    end

    local function getPlayerNames()
        local names = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                table.insert(names, plr.Name)
            end
        end
        return names
    end

    local function findAllCashPads()
        local pads = {}
        local plots = workspace:FindFirstChild("Plots")
        if not plots then return pads end
        for _, d in ipairs(plots:GetDescendants()) do
            if d.Name == "CollectPad" and d:IsA("BasePart") and d:FindFirstChildWhichIsA("TouchTransmitter", true) then
                table.insert(pads, d)
            end
        end
        return pads
    end

    local function getClosestPad()
        local pads = findAllCashPads()
        local root = getRoot()
        if #pads == 0 or not root then return nil end
        local rootPos = root.Position
        table.sort(pads, function(a, b)
            return (a.Position - rootPos).Magnitude < (b.Position - rootPos).Magnitude
        end)
        return pads[1]
    end

    local function collectCash()
        if collecting then return end
        collecting = true
        local char = LocalPlayer.Character
        local root = getRoot()
        local hum = getHumanoid()
        if not char or not root or not hum or hum.Health <= 0 then
            collecting = false
            return
        end

        local pad = getClosestPad()
        if not pad then
            notify("Cash", "Kein Pad gefunden")
            collecting = false
            return
        end

        local oldCFrame = root.CFrame

        local savedTransparency = {}
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                savedTransparency[p] = p.Transparency
                p.Transparency = 1
            elseif p:IsA("Decal") or p:IsA("Texture") then
                savedTransparency[p] = p.Transparency
                p.Transparency = 1
            end
        end

        root.CFrame = pad.CFrame + Vector3.new(0, 2, 0)
        task.wait(0.4)

        for i = 1, 3 do
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    pcall(function()
                        firetouchinterest(p, pad, 0)
                        firetouchinterest(p, pad, 1)
                    end)
                end
            end
            task.wait(0.15)
        end

        local prompt = pad:FindFirstChildOfClass("ProximityPrompt")
            or (pad.Parent and pad.Parent:FindFirstChildOfClass("ProximityPrompt"))
        if prompt then
            pcall(function() fireproximityprompt(prompt) end)
        end

        task.wait(0.3)
        root.CFrame = oldCFrame
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero

        for obj, t in pairs(savedTransparency) do
            if obj and obj.Parent then
                obj.Transparency = t
            end
        end

        collecting = false
    end

    local function teleportToPlayer(name)
        local plr = Players:FindFirstChild(name)
        local root = getRoot()
        local targetRoot = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if not root or not targetRoot then
            notify("Teleport", "Spieler nicht gefunden")
            return
        end
        root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
    end

    local function teleportToCashPad()
        local root = getRoot()
        local pad = getClosestPad()
        if not root or not pad then
            notify("Teleport", "Kein Pad gefunden")
            return
        end
        root.CFrame = pad.CFrame + Vector3.new(0, 3, 0)
        notify("Teleport", "Zum Cash-Pad teleportiert")
    end

    local function setFullbright(state)
        if state then
            if not lightingBackup then
                lightingBackup = {
                    Brightness = Lighting.Brightness,
                    ClockTime = Lighting.ClockTime,
                    Ambient = Lighting.Ambient,
                    OutdoorAmbient = Lighting.OutdoorAmbient,
                    GlobalShadows = Lighting.GlobalShadows,
                    FogStart = Lighting.FogStart,
                    FogEnd = Lighting.FogEnd,
                }
            end
            Lighting.Brightness = 3
            Lighting.ClockTime = 14
            Lighting.Ambient = Color3.fromRGB(180, 180, 180)
            Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
            Lighting.GlobalShadows = false
        elseif lightingBackup then
            Lighting.Brightness = lightingBackup.Brightness
            Lighting.ClockTime = lightingBackup.ClockTime
            Lighting.Ambient = lightingBackup.Ambient
            Lighting.OutdoorAmbient = lightingBackup.OutdoorAmbient
            Lighting.GlobalShadows = lightingBackup.GlobalShadows
            Lighting.FogStart = lightingBackup.FogStart
            Lighting.FogEnd = lightingBackup.FogEnd
            lightingBackup = nil
        end
    end

    local function setNoFog(state)
        if state then
            if not lightingBackup then
                lightingBackup = {
                    Brightness = Lighting.Brightness,
                    ClockTime = Lighting.ClockTime,
                    Ambient = Lighting.Ambient,
                    OutdoorAmbient = Lighting.OutdoorAmbient,
                    GlobalShadows = Lighting.GlobalShadows,
                    FogStart = Lighting.FogStart,
                    FogEnd = Lighting.FogEnd,
                }
            else
                lightingBackup.FogStart = lightingBackup.FogStart or Lighting.FogStart
                lightingBackup.FogEnd = lightingBackup.FogEnd or Lighting.FogEnd
            end
            Lighting.FogStart = 100000
            Lighting.FogEnd = 100000
        else
            Lighting.FogStart = 0
            Lighting.FogEnd = 100000
        end
    end

    Main:CreateButton({
        name = "Invisible laden",
        callback = function()
            pcall(function() loadstring(game:HttpGet("https://gistpad.com/raw/invisible-by-coolstudios"))() end)
            notify("Military Hub", "Invisible geladen")
        end,
    })

    Main:CreateButton({
        name = "Fly2 laden",
        callback = function()
            pcall(function() loadstring(game:HttpGet("https://gistpad.com/raw/fly2-by-coolstudios"))() end)
            notify("Military Hub", "Fly2 geladen")
        end,
    })

    Main:CreateButton({
        name = "Beides laden",
        callback = function()
            pcall(function() loadstring(game:HttpGet("https://gistpad.com/raw/invisible-by-coolstudios"))() end)
            task.wait(0.5)
            pcall(function() loadstring(game:HttpGet("https://gistpad.com/raw/fly2-by-coolstudios"))() end)
            notify("Military Hub", "Beide geladen")
        end,
    })

    EspTab:CreateToggle({
        name = "ESP",
        flag = "ESP",
        callback = function(v) Config.espEnabled = v end,
    })

    EspTab:CreateToggle({
        name = "Outline",
        flag = "EspOutline",
        value = true,
        callback = function(v) Config.espOutline = v end,
    })

    EspTab:CreateToggle({
        name = "Fill",
        flag = "EspFill",
        value = true,
        callback = function(v) Config.espFill = v end,
    })

    EspTab:CreateToggle({
        name = "Name",
        flag = "EspName",
        value = true,
        callback = function(v) Config.espNames = v end,
    })

    EspTab:CreateToggle({
        name = "Health",
        flag = "EspHealth",
        value = true,
        callback = function(v) Config.espHealth = v end,
    })

    EspTab:CreateToggle({
        name = "Distance",
        flag = "EspDist",
        value = true,
        callback = function(v) Config.espDistance = v end,
    })

    EspTab:CreateToggle({
        name = "Speed",
        flag = "EspSpeed",
        value = true,
        callback = function(v) Config.espSpeed = v end,
    })

    EspTab:CreateColorPicker({
        name = "Farbe",
        flag = "EspColor",
        value = Color3.fromRGB(255, 0, 0),
        callback = function(v) Config.espColor = v end,
    })

    EspTab:CreateButton({
        name = "Cash-Pads markieren",
        callback = function()
            local pads = findAllCashPads()
            for _, pad in ipairs(pads) do
                pcall(function()
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(0, 255, 100)
                    h.OutlineColor = Color3.fromRGB(0, 255, 100)
                    h.FillTransparency = 0.5
                    h.Adornee = pad
                    h.Parent = pad
                end)
            end
            notify("Cash", #pads .. " Pads markiert")
        end,
    })

    AimTab:CreateToggle({
        name = "Aimbot (Rechtsklick)",
        flag = "Aimbot",
        callback = function(v) Config.aimbot = v end,
    })

    AimTab:CreateToggle({
        name = "Wall Check",
        flag = "WallCheck",
        value = true,
        callback = function(v) Config.aimWallCheck = v end,
    })

    AimTab:CreateSlider({
        name = "FOV",
        flag = "AimFov",
        range = {50, 500},
        value = 120,
        callback = function(v) Config.aimFov = v end,
    })

    friendlyDropdown = AimTab:CreateDropdown({
        name = "Friendly",
        flag = "Friendly",
        options = getPlayerNames(),
        multiSelect = true,
        callback = function(selected)
            friendList = {}
            for _, name in ipairs(selected or {}) do
                friendList[name] = true
            end
        end,
    })

    AimTab:CreateButton({
        name = "Friendly Liste aktualisieren",
        callback = function()
            local names = getPlayerNames()
            pcall(function()
                friendlyDropdown:Refresh(names)
            end)
            notify("Aimbot", #names .. " Spieler geladen")
        end,
    })

    MoveTab:CreateSlider({
        name = "WalkSpeed",
        flag = "WalkSpeed",
        range = {16, 300},
        value = 16,
        callback = function(v)
            Config.walkSpeed = v
            local h = getHumanoid()
            if h then h.WalkSpeed = v end
        end,
    })

    MoveTab:CreateSlider({
        name = "JumpPower",
        flag = "JumpPower",
        range = {50, 300},
        value = 50,
        callback = function(v)
            Config.jumpPower = v
            local h = getHumanoid()
            if h then h.UseJumpPower = true h.JumpPower = v end
        end,
    })

    MoveTab:CreateToggle({
        name = "Noclip",
        flag = "Noclip",
        callback = function(v) Config.noclip = v end,
    })

    MoveTab:CreateToggle({
        name = "Infinite Jump",
        flag = "InfJump",
        callback = function(v) Config.infJump = v end,
    })

    tpDropdown = TpTab:CreateDropdown({
        name = "Spieler",
        flag = "TpPlayer",
        options = getPlayerNames(),
        multiSelect = false,
        callback = function() end,
    })

    TpTab:CreateButton({
        name = "Zu Spieler teleportieren",
        callback = function()
            local sel = nil
            pcall(function()
                sel = tpDropdown:GetValue()
            end)
            local name = type(sel) == "table" and sel[1] or sel
            if not name then
                notify("Teleport", "Kein Spieler gewählt")
                return
            end
            teleportToPlayer(name)
            notify("Teleport", "Zu " .. tostring(name) .. " teleportiert")
        end,
    })

    TpTab:CreateButton({
        name = "Spielerliste aktualisieren",
        callback = function()
            local names = getPlayerNames()
            pcall(function() tpDropdown:Refresh(names) end)
            notify("Teleport", #names .. " Spieler geladen")
        end,
    })

    TpTab:CreateButton({
        name = "Zum nächsten Cash-Pad",
        callback = function()
            teleportToCashPad()
        end,
    })

    CashTab:CreateToggle({
        name = "Auto Cash",
        flag = "AutoCash",
        callback = function(v) Config.autoCash = v end,
    })

    CashTab:CreateSlider({
        name = "Cash Delay",
        flag = "CashDelay",
        range = {0.5, 5},
        value = 1,
        callback = function(v) Config.cashDelay = v end,
    })

    CashTab:CreateButton({
        name = "Jetzt sammeln",
        callback = function()
            task.spawn(collectCash)
        end,
    })

    MiscTab:CreateToggle({
        name = "Fullbright",
        flag = "Fullbright",
        callback = function(v)
            Config.fullbright = v
            setFullbright(v)
        end,
    })

    MiscTab:CreateToggle({
        name = "Nebel entfernen",
        flag = "NoFog",
        callback = function(v)
            Config.noFog = v
            setNoFog(v)
        end,
    })

    MiscTab:CreateToggle({
        name = "Anti-AFK",
        flag = "AntiAfk",
        callback = function(v) Config.antiAfk = v end,
    })

    MiscTab:CreateToggle({
        name = "Auto Prompt (Plots)",
        flag = "AutoPrompt",
        callback = function(v) Config.autoPrompt = v end,
    })

    MiscTab:CreateButton({
        name = "Rejoin",
        callback = function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end,
    })

    MiscTab:CreateButton({
        name = "Unload",
        callback = function()
            running = false
            for _, o in pairs(espObjects) do
                pcall(function() o.highlight:Destroy() end)
                pcall(function() o.billboard:Destroy() end)
            end
            espObjects = {}
            fovCircle:Remove()
            Window:Unload()
        end,
    })

    UserInputService.JumpRequest:Connect(function()
        if Config.infJump then
            local h = getHumanoid()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)

    LocalPlayer.Idled:Connect(function()
        if not Config.antiAfk then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end)

    local function createEsp(plr)
        if espObjects[plr] then return end
        local c = plr.Character
        local head = c and c:FindFirstChild("Head")
        if not head then return end

        local highlight = Instance.new("Highlight")
        highlight.FillTransparency = Config.espFill and 0.6 or 1
        highlight.OutlineTransparency = Config.espOutline and 0 or 1
        highlight.FillColor = Config.espColor
        highlight.OutlineColor = Config.espColor
        highlight.Parent = c

        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(0, 150, 0, 70)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = head

        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1, 0, 1, 0)
        text.BackgroundTransparency = 1
        text.TextColor3 = Color3.new(1, 1, 1)
        text.TextStrokeTransparency = 0.3
        text.Font = Enum.Font.SourceSansBold
        text.TextSize = 14
        text.Text = ""
        text.Parent = billboard

        espObjects[plr] = {highlight = highlight, billboard = billboard, text = text, char = c}
    end

    local fovCircle = Drawing.new("Circle")
    fovCircle.Visible = false
    fovCircle.Thickness = 1
    fovCircle.NumSides = 64
    fovCircle.Filled = false
    fovCircle.Color = Color3.fromRGB(255, 255, 255)
    fovCircle.Transparency = 0.7

    local lastCash = 0
    local lastPrompt = 0

    RunService.RenderStepped:Connect(function()
        if not running then return end

        if Config.noclip then
            local c = LocalPlayer.Character
            if c then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end

        if Config.espEnabled then
            local root = getRoot()
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                    local head = plr.Character:FindFirstChild("Head")
                    if hrp and hum and head and hum.Health > 0 then
                        local o = espObjects[plr]
                        if not o or o.char ~= plr.Character then
                            if o then
                                pcall(function() o.highlight:Destroy() end)
                                pcall(function() o.billboard:Destroy() end)
                                espObjects[plr] = nil
                            end
                            createEsp(plr)
                            o = espObjects[plr]
                        end
                        if o and o.text then
                            local lines = {}
                            local friend = isFriend(plr)
                            if Config.espNames then
                                table.insert(lines, plr.DisplayName .. (friend and " [F]" or ""))
                            end
                            if Config.espHealth then table.insert(lines, "HP: " .. math.floor(hum.Health)) end
                            if Config.espDistance and root then
                                table.insert(lines, math.floor((hrp.Position - root.Position).Magnitude) .. "m")
                            end
                            if Config.espSpeed then
                                table.insert(lines, math.floor(hrp.AssemblyLinearVelocity.Magnitude) .. " spd")
                            end
                            o.text.Text = table.concat(lines, "\n")
                            if o.highlight then
                                o.highlight.FillColor = friend and Color3.fromRGB(0, 255, 0) or Config.espColor
                                o.highlight.OutlineColor = friend and Color3.fromRGB(0, 255, 0) or Config.espColor
                                o.highlight.FillTransparency = Config.espFill and 0.6 or 1
                                o.highlight.OutlineTransparency = Config.espOutline and 0 or 1
                            end
                        end
                    else
                        local o = espObjects[plr]
                        if o then
                            pcall(function() o.highlight:Destroy() end)
                            pcall(function() o.billboard:Destroy() end)
                            espObjects[plr] = nil
                        end
                    end
                end
            end
        else
            for plr, o in pairs(espObjects) do
                pcall(function() o.highlight:Destroy() end)
                pcall(function() o.billboard:Destroy() end)
                espObjects[plr] = nil
            end
        end

        fovCircle.Visible = Config.aimbot
        if Config.aimbot then
            local mouse = UserInputService:GetMouseLocation()
            fovCircle.Position = mouse
            fovCircle.Radius = Config.aimFov
        end

        local aiming = Config.aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        if aiming then
            local target = getTargetInFov()
            if target and target.Character then
                local head = target.Character:FindFirstChild("Head")
                if head then
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
                end
            end
        end

        if Config.autoCash and not collecting and os.clock() - lastCash >= Config.cashDelay then
            lastCash = os.clock()
            task.spawn(collectCash)
        end

        if Config.autoPrompt and os.clock() - lastPrompt >= 0.5 then
            lastPrompt = os.clock()
            local plots = workspace:FindFirstChild("Plots")
            if plots then
                local root = getRoot()
                if root then
                    for _, d in ipairs(plots:GetDescendants()) do
                        if d:IsA("ProximityPrompt") and d.Enabled then
                            local part = d.Parent
                            if part and part:IsA("BasePart") and (part.Position - root.Position).Magnitude <= d.MaxActivationDistance then
                                pcall(function() fireproximityprompt(d) end)
                            end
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