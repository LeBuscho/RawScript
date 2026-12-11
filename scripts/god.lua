local ok, err = pcall(function()
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TeleportService = game:GetService("TeleportService")
    local VirtualUser = game:GetService("VirtualUser")

    repeat
        task.wait()
    until Players.LocalPlayer

    local LocalPlayer = Players.LocalPlayer

    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

    local Window = Rayfield:CreateWindow({
        name = "+1 God Evolution",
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
    local ClickTab = Window:CreateTab({ name = "Click" })
    local RebirthTab = Window:CreateTab({ name = "Rebirth" })
    local AttackTab = Window:CreateTab({ name = "Attack" })
    local MoveTab = Window:CreateTab({ name = "Movement" })
    local MiscTab = Window:CreateTab({ name = "Misc" })

    local Config = {
        autoClick = false,
        clickDelay = 0.1,
        autoRebirth = false,
        rebirthDelay = 1,
        autoAttack = false,
        attackDelay = 0.15,
        attackSkills = { "E", "R", "M1" },
        walkSpeed = 16,
        jumpPower = 50,
        noclip = false,
        infJump = false,
        antiAfk = false,
    }

    local running = true
    local lastClick = 0
    local lastRebirth = 0
    local lastAttack = 0
    local attackIndex = 1

    local function notify(t, c)
        pcall(function()
            Window:Notify({ title = t, content = c, duration = 3 })
        end)
    end

    local function getHumanoid()
        local c = LocalPlayer.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end

    local function fireClick()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local click = remotes and remotes:FindFirstChild("RequestClick")
        if click and click:IsA("RemoteEvent") then
            pcall(function()
                click:FireServer()
            end)
        end
    end

    local function fireRebirth()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local rebirth = remotes and remotes:FindFirstChild("RequestRebirth")
        if rebirth then
            pcall(function()
                if rebirth:IsA("RemoteFunction") then
                    rebirth:InvokeServer()
                elseif rebirth:IsA("RemoteEvent") then
                    rebirth:FireServer()
                end
            end)
        end
    end

    local function fireAttack()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local skill = remotes and remotes:FindFirstChild("UseSkill")
        if not skill or not skill:IsA("RemoteEvent") then
            return
        end
        local key = Config.attackSkills[attackIndex]
        attackIndex = attackIndex % #Config.attackSkills + 1
        local look = workspace.CurrentCamera.CFrame.LookVector
        pcall(function()
            skill:FireServer(key, look.X, look.Z)
        end)
    end

    Main:CreateButton({
        name = "Invisible laden",
        callback = function()
            pcall(function()
                loadstring(game:HttpGet("https://gistpad.com/raw/invisible-by-coolstudios"))()
            end)
            notify("Main", "Invisible geladen")
        end,
    })

    Main:CreateButton({
        name = "Fly2 laden",
        callback = function()
            pcall(function()
                loadstring(game:HttpGet("https://gistpad.com/raw/fly2-by-coolstudios"))()
            end)
            notify("Main", "Fly2 geladen")
        end,
    })

    Main:CreateButton({
        name = "Beides laden",
        callback = function()
            pcall(function()
                loadstring(game:HttpGet("https://gistpad.com/raw/invisible-by-coolstudios"))()
            end)
            task.wait(0.5)
            pcall(function()
                loadstring(game:HttpGet("https://gistpad.com/raw/fly2-by-coolstudios"))()
            end)
            notify("Main", "Beide geladen")
        end,
    })

    ClickTab:CreateToggle({
        name = "Auto Click",
        flag = "AutoClick",
        callback = function(v)
            Config.autoClick = v
        end,
    })

    ClickTab:CreateSlider({
        name = "Click Delay",
        flag = "ClickDelay",
        range = { 0.05, 1 },
        increment = 0.05,
        value = 0.1,
        callback = function(v)
            Config.clickDelay = v
        end,
    })

    ClickTab:CreateButton({
        name = "Einmal klicken",
        callback = function()
            fireClick()
            notify("Click", "geklickt")
        end,
    })

    RebirthTab:CreateToggle({
        name = "Auto Rebirth",
        flag = "AutoRebirth",
        callback = function(v)
            Config.autoRebirth = v
        end,
    })

    RebirthTab:CreateSlider({
        name = "Rebirth Delay",
        flag = "RebirthDelay",
        range = { 0.5, 5 },
        increment = 0.5,
        value = 1,
        callback = function(v)
            Config.rebirthDelay = v
        end,
    })

    RebirthTab:CreateButton({
        name = "Jetzt Rebirth",
        callback = function()
            fireRebirth()
            notify("Rebirth", "gesendet")
        end,
    })

    AttackTab:CreateToggle({
        name = "Auto Attack (E / R / M1)",
        flag = "AutoAttack",
        callback = function(v)
            Config.autoAttack = v
        end,
    })

    AttackTab:CreateSlider({
        name = "Attack Delay",
        flag = "AttackDelay",
        range = { 0.05, 1 },
        increment = 0.05,
        value = 0.15,
        callback = function(v)
            Config.attackDelay = v
        end,
    })

    AttackTab:CreateButton({
        name = "Einmal angreifen",
        callback = function()
            fireAttack()
            notify("Attack", "gesendet")
        end,
    })

    MoveTab:CreateSlider({
        name = "WalkSpeed",
        flag = "WalkSpeed",
        range = { 16, 300 },
        value = 16,
        callback = function(v)
            Config.walkSpeed = v
            local h = getHumanoid()
            if h then
                h.WalkSpeed = v
            end
        end,
    })

    MoveTab:CreateSlider({
        name = "JumpPower",
        flag = "JumpPower",
        range = { 50, 300 },
        value = 50,
        callback = function(v)
            Config.jumpPower = v
            local h = getHumanoid()
            if h then
                h.UseJumpPower = true
                h.JumpPower = v
            end
        end,
    })

    MoveTab:CreateToggle({
        name = "Noclip",
        flag = "Noclip",
        callback = function(v)
            Config.noclip = v
        end,
    })

    MoveTab:CreateToggle({
        name = "Infinite Jump",
        flag = "InfJump",
        callback = function(v)
            Config.infJump = v
        end,
    })

    MiscTab:CreateToggle({
        name = "Anti-AFK",
        flag = "AntiAfk",
        callback = function(v)
            Config.antiAfk = v
        end,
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
            Window:Unload()
        end,
    })

    UIS.JumpRequest:Connect(function()
        if Config.infJump then
            local h = getHumanoid()
            if h then
                h:ChangeState(Enum.HumanoidStateType.Jumping)
            end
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
        if not running then
            return
        end

        if Config.noclip then
            local c = LocalPlayer.Character
            if c then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then
                        p.CanCollide = false
                    end
                end
            end
        end

        local now = os.clock()

        if Config.autoClick and now - lastClick >= Config.clickDelay then
            lastClick = now
            fireClick()
        end

        if Config.autoRebirth and now - lastRebirth >= Config.rebirthDelay then
            lastRebirth = now
            fireRebirth()
        end

        if Config.autoAttack and now - lastAttack >= Config.attackDelay then
            lastAttack = now
            fireAttack()
        end
    end)

    notify("+1 God Evolution", "geladen")
end)

if not ok then
    warn("+1 God Evolution Fehler: " .. tostring(err))
end