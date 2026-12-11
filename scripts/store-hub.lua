local ok, err = pcall(function()
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local Lighting = game:GetService("Lighting")
    local TeleportService = game:GetService("TeleportService")
    local VirtualUser = game:GetService("VirtualUser")

    repeat
        task.wait()
    until Players.LocalPlayer

    local LocalPlayer = Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

    local Window = Rayfield:CreateWindow({
        name = "Store Hub",
        subtitle = "by CoolStudios",
        theme = "amethyst",
        sidebarLayout = true,
        configuration = {
            autoSave = false,
            autoLoad = false,
        },
    })

    task.wait(0.5)

    local Main = Window:CreateTab({ name = "Main" })
    local EspTab = Window:CreateTab({ name = "ESP" })
    local MoveTab = Window:CreateTab({ name = "Movement" })
    local CollectTab = Window:CreateTab({ name = "Collect" })
    local VisualsTab = Window:CreateTab({ name = "Visuals" })
    local MiscTab = Window:CreateTab({ name = "Misc" })

    local Config = {
        fullbright = false,
        autoCollect = false,
        collectDelay = 0.8,
        collectRange = 50,
        espEnemies = false,
        espColor = Color3.fromRGB(255, 60, 60),
        walkSpeed = 16,
        jumpPower = 50,
        noclip = false,
        infJump = false,
        antiAfk = false,
    }

    local running = true
    local espObjects = {}
    local lastCollect = 0
    local originalLighting = nil

    local function notify(t, c)
        pcall(function()
            Window:Notify({ title = t, content = c, duration = 3 })
        end)
    end

    local function getRoot()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getHumanoid()
        local c = LocalPlayer.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end

    local function applyFullbright()
        if not originalLighting then
            originalLighting = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                GlobalShadows = Lighting.GlobalShadows,
                FogEnd = Lighting.FogEnd,
            }
        end
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
    end

    local function restoreLighting()
        if originalLighting then
            for k, v in pairs(originalLighting) do
                Lighting[k] = v
            end
            originalLighting = nil
        end
    end

    local function findCollectibles()
        local results = {}
        local root = getRoot()
        if not root then return results end
        local origin = root.Position
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local dist = (obj.Position - origin).Magnitude
                if dist <= Config.collectRange then
                    local touch = obj:FindFirstChild("TouchInterest")
                    local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                    if touch or prompt then
                        table.insert(results, {part = obj, touch = touch, prompt = prompt, dist = dist})
                    end
                end
            end
        end
        table.sort(results, function(a, b) return a.dist < b.dist end)
        return results
    end

    local function collectNearest()
        local items = findCollectibles()
        if #items == 0 then return end
        local item = items[1]
        local root = getRoot()
        if not root then return end
        local oldCFrame = root.CFrame
        root.CFrame = item.part.CFrame + Vector3.new(0, 3, 0)
        task.wait(0.1)
        if item.touch then
            pcall(function()
                firetouchinterest(root, item.part, 0)
                task.wait(0.05)
                firetouchinterest(root, item.part, 1)
            end)
        end
        if item.prompt then
            pcall(function()
                fireproximityprompt(item.prompt)
            end)
        end
        task.wait(0.1)
        root.CFrame = oldCFrame
        root.AssemblyLinearVelocity = Vector3.zero
    end

    local function createEnemyEsp(model)
        if espObjects[model] then return end
        local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
        if not head then return end
        local highlight = Instance.new("Highlight")
        highlight.FillColor = Config.espColor
        highlight.OutlineColor = Config.espColor
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.Adornee = model
        highlight.Parent = model
        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(0, 120, 0, 40)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = head
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextStrokeTransparency = 0.3
        label.Font = Enum.Font.GothamBold
        label.TextSize = 14
        label.Text = model.Name
        label.Parent = billboard
        espObjects[model] = {highlight = highlight, billboard = billboard}
    end

    local function clearEsp()
        for model, data in pairs(espObjects) do
            pcall(function() data.highlight:Destroy() end)
            pcall(function() data.billboard:Destroy() end)
            espObjects[model] = nil
        end
    end

    Main:CreateButton({
        name = "Rejoin",
        callback = function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end,
    })

    EspTab:CreateToggle({
        name = "Enemy ESP",
        flag = "EnemyEsp",
        callback = function(v)
            Config.espEnemies = v
            if not v then clearEsp() end
        end,
    })

    EspTab:CreateColorPicker({
        name = "ESP Farbe",
        flag = "EspColor",
        value = Color3.fromRGB(255, 60, 60),
        callback = function(v)
            Config.espColor = v
            clearEsp()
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

    CollectTab:CreateToggle({
        name = "Auto Collect",
        flag = "AutoCollect",
        callback = function(v) Config.autoCollect = v end,
    })

    CollectTab:CreateSlider({
        name = "Collect Delay",
        flag = "CollectDelay",
        range = {0.3, 3},
        value = 0.8,
        callback = function(v) Config.collectDelay = v end,
    })

    CollectTab:CreateSlider({
        name = "Collect Range",
        flag = "CollectRange",
        range = {10, 200},
        value = 50,
        callback = function(v) Config.collectRange = v end,
    })

    CollectTab:CreateButton({
        name = "Jetzt sammeln",
        callback = function()
            task.spawn(collectNearest)
            notify("Collect", "Sammle...")
        end,
    })

    VisualsTab:CreateToggle({
        name = "Fullbright Loop",
        flag = "Fullbright",
        callback = function(v)
            Config.fullbright = v
            if v then
                applyFullbright()
            else
                restoreLighting()
            end
        end,
    })

    MiscTab:CreateToggle({
        name = "Anti-AFK",
        flag = "AntiAfk",
        callback = function(v) Config.antiAfk = v end,
    })

    MiscTab:CreateButton({
        name = "Unload",
        callback = function()
            running = false
            clearEsp()
            restoreLighting()
            Window:Unload()
        end,
    })

    UIS.JumpRequest:Connect(function()
        if Config.infJump then
            local h = getHumanoid()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end)

    LocalPlayer.Idled:Connect(function()
        if Config.antiAfk then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end)

    RunService.RenderStepped:Connect(function()
        if not running then return end

        if Config.fullbright then
            applyFullbright()
        end

        if Config.noclip then
            local c = LocalPlayer.Character
            if c then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end

        if Config.espEnemies then
            local enemies = workspace:FindFirstChild("Enemies")
            if enemies then
                for _, model in ipairs(enemies:GetChildren()) do
                    if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
                        createEnemyEsp(model)
                    end
                end
            end
            for model, data in pairs(espObjects) do
                if not model.Parent then
                    pcall(function() data.highlight:Destroy() end)
                    pcall(function() data.billboard:Destroy() end)
                    espObjects[model] = nil
                end
            end
        end

        if Config.autoCollect and os.clock() - lastCollect >= Config.collectDelay then
            lastCollect = os.clock()
            task.spawn(collectNearest)
        end
    end)

    notify("Store Hub", "geladen")
end)

if not ok then
    warn("Store Hub Fehler: " .. tostring(err))
end