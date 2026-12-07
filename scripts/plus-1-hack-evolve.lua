local ok, err = pcall(function()

    local timeout = 0
    while not game:IsLoaded() and timeout < 10 do
        task.wait(0.5)
        timeout += 1
    end

    local Players           = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local VirtualUser       = game:GetService("VirtualUser")
    local LocalPlayer       = Players.LocalPlayer

    timeout = 0
    while not LocalPlayer and timeout < 10 do
        task.wait(0.5)
        LocalPlayer = Players.LocalPlayer
        timeout += 1
    end

    local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

    local Window = Rayfield:CreateWindow({
        name = "+1 Hack Evolve",
        subtitle = "Auto Hack / Rebirth / Click",
        theme = "amethyst",
        sidebarLayout = true,
        configuration = {
            autoSave = true,
            autoLoad = true,
            fileName = "Plus1HackEvolve",
        },
    })

    local HackTab = Window:CreateTab({ name = "Hack Door" })
    local ClickTab = Window:CreateTab({ name = "Click to Earn" })
    local RebTab  = Window:CreateTab({ name = "Rebirth" })
    local SetTab  = Window:CreateTab({ name = "Settings" })
    local MiscTab = Window:CreateTab({ name = "Misc" })

    local notify = function(t, c)
        pcall(function()
            if Window.Notify then
                Window:Notify({ title = t, content = c, duration = 3 })
            elseif Window.Toast then
                Window:Toast({ title = t, subtitle = c, duration = 3 })
            end
        end)
    end

    local HACK_DISTANCE = 2884.1999999999944
    local MAX_STAGE     = 35

    local Config = {
        autoHack       = false,
        hackDelay      = 0.25,
        autoClick      = false,
        clickDelay     = 0.05,
        autoRebirth    = false,
        rebirthDelay   = 1,
        startStage     = 1,
        antiAfk        = true,
    }

    local function getRemote(path, className)
        local node = ReplicatedStorage
        for _, seg in ipairs(path) do
            node = node and node:FindFirstChild(seg)
        end
        if node and (not className or node:IsA(className)) then
            return node
        end
        return nil
    end

    local function hackDoor()
        local remote = getRemote({ "Remotes", "HackDoor" }, "RemoteEvent")
        if not remote then return false end
        for stage = Config.startStage, MAX_STAGE do
            if not Config.autoHack and not Config._singleRun then return false end
            pcall(function()
                remote:FireServer(1, stage, HACK_DISTANCE)
            end)
            task.wait(Config.hackDelay)
        end
        return true
    end

    local function fireRebirth()
        local remote = ReplicatedStorage:FindFirstChild("RebirthRemote")
        if not remote then return false end
        pcall(function()
            if firesignal and remote.OnClientEvent then
                firesignal(remote.OnClientEvent, 1)
            end
        end)
        return true
    end

    local function fireClick()
        local remote = getRemote({ "Remotes", "ClickToEarn" }, "RemoteEvent")
        if not remote then return false end
        pcall(function()
            remote:FireServer()
        end)
        return true
    end

    HackTab:CreateSection({ name = "Auto Hack Door" })

    HackTab:CreateParagraph and HackTab:CreateParagraph({
        name = "Stages 1 - 35",
        description = "Feuert HackDoor mit jeweils der Stage als 2. Argument.",
    })

    HackTab:CreateToggle({
        name = "Auto Hack Door (Loop)",
        flag = "AutoHack",
        value = false,
        callback = function(v) Config.autoHack = v end,
    })

    HackTab:CreateSlider({
        name = "Hack Delay",
        range = { 0.05, 2 },
        increment = 0.05,
        value = 0.25,
        suffix = "s",
        flag = "HackDelay",
        callback = function(v) Config.hackDelay = v end,
    })

    HackTab:CreateSlider({
        name = "Start Stage",
        range = { 1, 35 },
        increment = 1,
        value = 1,
        flag = "StartStage",
        callback = function(v) Config.startStage = v end,
    })

    HackTab:CreateButton({
        name = "Alle Stages 1-35 einmal feuern",
        callback = function()
            task.spawn(function()
                local remote = getRemote({ "Remotes", "HackDoor" }, "RemoteEvent")
                if not remote then
                    notify("HackDoor", "Remote nicht gefunden")
                    return
                end
                for stage = Config.startStage, MAX_STAGE do
                    pcall(function()
                        remote:FireServer(1, stage, HACK_DISTANCE)
                    end)
                    task.wait(Config.hackDelay)
                end
                notify("HackDoor", "Stages " .. Config.startStage .. "-" .. MAX_STAGE .. " gefeuert")
            end)
        end,
    })

    ClickTab:CreateSection({ name = "Click to Earn" })

    ClickTab:CreateToggle({
        name = "Auto Click to Earn",
        flag = "AutoClick",
        value = false,
        callback = function(v) Config.autoClick = v end,
    })

    ClickTab:CreateSlider({
        name = "Click Delay",
        range = { 0.01, 1 },
        increment = 0.01,
        value = 0.05,
        suffix = "s",
        flag = "ClickDelay",
        callback = function(v) Config.clickDelay = v end,
    })

    ClickTab:CreateButton({
        name = "1x Click to Earn",
        callback = function()
            local ok2 = fireClick()
            notify("ClickToEarn", ok2 and "gefeuert" or "Remote nicht gefunden")
        end,
    })

    RebTab:CreateSection({ name = "Rebirth" })

    RebTab:CreateToggle({
        name = "Auto Rebirth",
        flag = "AutoRebirth",
        value = false,
        callback = function(v) Config.autoRebirth = v end,
    })

    RebTab:CreateSlider({
        name = "Rebirth Delay",
        range = { 0.2, 10 },
        increment = 0.2,
        value = 1,
        suffix = "s",
        flag = "RebirthDelay",
        callback = function(v) Config.rebirthDelay = v end,
    })

    RebTab:CreateButton({
        name = "1x Rebirth",
        callback = function()
            local ok2 = fireRebirth()
            notify("Rebirth", ok2 and "gefeuert" or "Remote nicht gefunden")
        end,
    })

    SetTab:CreateSection({ name = "Timings & Limits" })

    SetTab:CreateSlider({
        name = "Max Stage",
        range = { 1, 35 },
        increment = 1,
        value = 35,
        flag = "MaxStage",
        callback = function(v) MAX_STAGE = v end,
    })

    SetTab:CreateToggle({
        name = "Anti AFK",
        flag = "AntiAfk",
        value = true,
        callback = function(v) Config.antiAfk = v end,
    })

    MiscTab:CreateSection({ name = "Sonstiges" })

    MiscTab:CreateButton({
        name = "Remotes Check",
        callback = function()
            local list = {}
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            if remotes then
                for _, c in ipairs(remotes:GetChildren()) do
                    table.insert(list, c.Name .. " (" .. c.ClassName .. ")")
                end
            end
            if ReplicatedStorage:FindFirstChild("RebirthRemote") then
                table.insert(list, "RebirthRemote (root)")
            end
            print(table.concat(list, "\n"))
            notify("Remotes", #list .. " gefunden (siehe Konsole)")
        end,
    })

    MiscTab:CreateButton({
        name = "Server Rejoin",
        callback = function()
            pcall(function()
                game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
            end)
        end,
    })

    MiscTab:CreateButton({
        name = "Script stoppen",
        callback = function()
            Config.autoHack = false
            Config.autoClick = false
            Config.autoRebirth = false
            pcall(function()
                Window:Set("AutoHack", false)
                Window:Set("AutoClick", false)
                Window:Set("AutoRebirth", false)
            end)
            notify("Stopp", "Alle Loops aus")
        end,
    })

    task.spawn(function()
        while true do
            if Config.autoHack then
                pcall(function() hackDoor() end)
            else
                task.wait(0.25)
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(Config.clickDelay)
            if Config.autoClick then
                pcall(fireClick)
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(Config.rebirthDelay)
            if Config.autoRebirth then
                pcall(fireRebirth)
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(60)
            if Config.antiAfk then
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
            end
        end
    end)

    notify("+1 Hack Evolve", "geladen")
end)

if not ok then
    warn("+1 Hack Evolve Fehler: " .. tostring(err) .. "\n" .. debug.traceback())
end