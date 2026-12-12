if not game:IsLoaded() then game.Loaded:Wait() end
repeat task.wait() until game.Players.LocalPlayer

local ok, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)
if not ok or not Rayfield then
    warn("Rayfield fehlt")
    return
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local function destroyNetworkPause()
    pcall(function()
        local np = CoreGui.RobloxGui["CoreScripts/NetworkPause"]
        if np then
            np:Destroy()
        end
    end)
end

destroyNetworkPause()

task.spawn(function()
    while true do
        task.wait(2)
        destroyNetworkPause()
    end
end)

LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
    destroyNetworkPause()
end)

task.spawn(function()
    while true do
        task.wait(45)
        pcall(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and not hum.SeatPart then
                hum.Jump = true
            end
        end)
        destroyNetworkPause()
    end
end)

local Window = Rayfield:CreateWindow({
    Name = "Xmas Farm",
    LoadingTitle = "Xmas Farm",
    LoadingSubtitle = "CoolStudios",
    Theme = "Amethyst",
    ConfigurationSaving = {Enabled = false},
    KeySystem = false
})

local Tab = Window:CreateTab("Farm")

local farming = false
local collecting = false
local paused = false
local selectedPlayer = "Niemand"
local waitTime = 10
local cookieWait = 0.25
local height = 300
local flySpeed = 500
local searchStep = 120
local searchMax = 900
local detourLen = 55
local tpOffset = 5
local tpSettle = 0.1

local function notify(t, c)
    pcall(function() Rayfield:Notify({Title = t, Content = tostring(c), Duration = 3}) end)
    print("[Farm]", t, c)
end

local function getVehiclePart()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if seat then
        local model = seat:FindFirstAncestorOfClass("Model")
        if model then
            return model.PrimaryPart or seat or model:FindFirstChildWhichIsA("BasePart", true)
        end
        return seat
    end
    return nil
end

local function resolveFolder(containerName, exactName, keyword)
    local container = workspace:FindFirstChild(containerName)
    if container then
        local direct = container:FindFirstChild(exactName)
        if direct then return direct end
        for _, c in ipairs(container:GetChildren()) do
            if string.find(string.lower(c.Name), keyword) then
                return c
            end
        end
    end
    for _, c in ipairs(workspace:GetChildren()) do
        if string.find(string.lower(c.Name), keyword) then
            return c
        end
    end
    return nil
end

local function findSnowmanFolder()
    return resolveFolder("Destructibles", "Xmas2026Snowman", "snowman")
end

local function findCookieFolder()
    return resolveFolder("Collectibles", "Xmas2026Cookies", "cookie")
end

local function cookieKey(obj)
    return obj.Name
end

local function snowKey(obj, part)
    return obj.Name .. "@" .. math.floor(part.Position.X / 40) .. "_" .. math.floor(part.Position.Z / 40)
end

local states = {
    Keks = {visited = {}, tries = {}, skipUntil = {}, known = {}, swept = {}, startPos = nil},
    Schnee = {visited = {}, tries = {}, skipUntil = {}, known = {}, swept = {}, startPos = nil}
}

local function recordKnown(state, pos)
    table.insert(state.known, pos)
    if #state.known > 3000 then
        local trimmed = {}
        for i = #state.known - 1499, #state.known do
            table.insert(trimmed, state.known[i])
        end
        state.known = trimmed
    end
end

local function resetState(state)
    state.visited = {}
    state.tries = {}
    state.skipUntil = {}
    state.swept = {}
end

local function frontier(state, fallback)
    local start = state.startPos or fallback
    local best, bestD = nil, -1
    for _, p in ipairs(state.known) do
        local d = (p - start).Magnitude
        if d > bestD then
            bestD = d
            best = p
        end
    end
    return best or fallback
end

local function nextSearchPoint(state, anchor)
    local f = frontier(state, anchor)
    for r = searchStep, searchMax, searchStep do
        for i = 0, 11 do
            local ang = (i / 12) * math.pi * 2
            local x = f.X + math.cos(ang) * r
            local z = f.Z + math.sin(ang) * r
            local cell = math.floor(x / searchStep) .. "_" .. math.floor(z / searchStep)
            if not state.swept[cell] then
                state.swept[cell] = true
                return Vector3.new(x, f.Y, z)
            end
        end
    end
    return nil
end

local function requestStream(pos)
    pcall(function()
        if LocalPlayer.RequestStreamAroundAsync then
            LocalPlayer:RequestStreamAroundAsync(pos)
        end
    end)
end

local function tpTo(part, targetPos, active)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    requestStream(targetPos)
    task.wait(tpSettle)
    if active and not active() then return false end
    pcall(function()
        part:SetNetworkOwner(LocalPlayer)
    end)
    pcall(function()
        part.AssemblyLinearVelocity = Vector3.zero
        part.AssemblyAngularVelocity = Vector3.zero
    end)
    local cf = CFrame.new(Vector3.new(targetPos.X, targetPos.Y + tpOffset, targetPos.Z))
    local done = pcall(function()
        part.CFrame = cf
        if root then
            root.CFrame = cf + Vector3.new(0, 2, 0)
        end
    end)
    task.wait(0.05)
    pcall(function()
        part.AssemblyLinearVelocity = Vector3.zero
    end)
    return done
end

local function rayParams(part)
    local p = RaycastParams.new()
    p.FilterType = Enum.RaycastFilterType.Exclude
    p.IgnoreWater = true
    local list = {}
    local char = LocalPlayer.Character
    if char then table.insert(list, char) end
    local model = part and part:FindFirstAncestorOfClass("Model")
    if model then table.insert(list, model) end
    p.FilterDescendantsInstances = list
    return p
end

local function straightDrive(part, targetPos, active, timeout)
    local t0 = os.clock()
    while part.Parent and active() do
        if os.clock() - t0 > (timeout or 6) then return false end
        local delta = targetPos - part.Position
        local dist = delta.Magnitude
        if dist < 8 then
            pcall(function()
                part.AssemblyLinearVelocity = Vector3.zero
                part.AssemblyAngularVelocity = Vector3.zero
            end)
            return true
        end
        local speed = math.min(flySpeed, math.max(70, flySpeed * (dist / 40)))
        pcall(function()
            part.AssemblyLinearVelocity = delta.Unit * speed
            part.AssemblyAngularVelocity = Vector3.zero
        end)
        RunService.Heartbeat:Wait()
    end
    return false
end

local function raycastDetour(part, targetPos, active)
    local origin = part.Position
    local params = rayParams(part)

    local downHit = workspace:Raycast(origin, Vector3.new(0, -14, 0), params)
    if downHit then
        straightDrive(part, origin + Vector3.new(0, 16, 0), active, 4)
        origin = part.Position
    end

    local dir = targetPos - origin
    local horiz = Vector3.new(dir.X, 0, dir.Z)
    if horiz.Magnitude < 1 then
        horiz = Vector3.new(1, 0, 0)
    end
    horiz = horiz.Unit

    local samples = {0, 25, -25, 50, -50, 75, -75, 90, -90, 115, -115, 135, -135, 160, -160, 180}
    local len = math.clamp(dir.Magnitude, 10, detourLen)
    local best, bestScore = nil, -math.huge
    local frontBlocked = false

    for _, a in ipairs(samples) do
        local d = (CFrame.Angles(0, math.rad(a), 0) * horiz).Unit
        local hit = workspace:Raycast(origin, d * len, params)
        if a == 0 and hit then frontBlocked = true end
        if not hit then
            local score = 100 - math.abs(a) + d:Dot(horiz) * 25
            if score > bestScore then
                bestScore = score
                best = origin + d * len
            end
        end
    end

    if not best then
        local upHit = workspace:Raycast(origin, Vector3.new(0, 70, 0), params)
        if upHit then return false, frontBlocked end
        best = origin + horiz * 30 + Vector3.new(0, 55, 0)
    end

    best = Vector3.new(best.X, math.max(best.Y, origin.Y + 8), best.Z)
    return straightDrive(part, best, active, 7), frontBlocked
end

local function pathAround(part, targetPos, active)
    local path = PathfindingService:CreatePath({
        AgentRadius = 4,
        AgentHeight = 9,
        AgentCanJump = true,
        AgentCanClimb = true,
        WaypointSpacing = 16,
        Costs = {Water = 20}
    })

    local okPath = pcall(function()
        path:ComputeAsync(part.Position, targetPos)
    end)
    if not okPath or path.Status ~= Enum.PathStatus.Success then
        return false
    end

    local waypoints = path:GetWaypoints()
    if #waypoints < 2 then return false end

    local limit = math.min(#waypoints, 25)
    for i = 2, limit do
        if not active() then return false end
        local cur = part.Position
        local wp = waypoints[i].Position + Vector3.new(0, 7, 0)
        local mid = Vector3.new(cur.X, math.max(cur.Y, wp.Y) + 22, cur.Z)
        straightDrive(part, mid, active, 5)
        if not straightDrive(part, wp, active, 5) then return false end
    end

    return (part.Position - targetPos).Magnitude < 70
end

local function driveTo(part, targetPos, active)
    local stuckPos = part.Position
    local stuckAt = os.clock()
    local started = os.clock()
    local escapes = 0

    while part.Parent and active() do
        if os.clock() - started > 32 then return false end
        local delta = targetPos - part.Position
        local dist = delta.Magnitude
        if dist < 10 then
            pcall(function()
                part.AssemblyLinearVelocity = Vector3.zero
                part.AssemblyAngularVelocity = Vector3.zero
            end)
            return true
        end

        local speed = flySpeed
        if dist < 40 then
            speed = math.max(40, flySpeed * (dist / 40))
        end
        pcall(function()
            part.AssemblyLinearVelocity = delta.Unit * speed
            part.AssemblyAngularVelocity = Vector3.zero
        end)

        if (part.Position - stuckPos).Magnitude < 2 then
            if os.clock() - stuckAt > 1.1 then
                escapes += 1
                if escapes > 7 then return false end

                local freed = false
                if escapes % 3 == 0 then
                    freed = pathAround(part, targetPos, active)
                else
                    freed = raycastDetour(part, targetPos, active)
                end

                if not freed then
                    straightDrive(part, part.Position + Vector3.new(0, 45, 0), active, 4)
                    local side = (CFrame.Angles(0, math.rad(escapes * 60), 0) * Vector3.new(1, 0, 0)) * 40
                    straightDrive(part, part.Position + side, active, 4)
                end

                stuckPos = part.Position
                stuckAt = os.clock()
            end
        else
            stuckPos = part.Position
            stuckAt = os.clock()
        end

        RunService.Heartbeat:Wait()
    end
    return false
end

local function flyTo(part, targetPos, active)
    local start = part.Position
    local up = Vector3.new(start.X, math.max(start.Y, targetPos.Y) + height, start.Z)
    local over = Vector3.new(targetPos.X, up.Y, targetPos.Z)
    local down = Vector3.new(targetPos.X, targetPos.Y + 7, targetPos.Z)
    if not driveTo(part, up, active) then return false end
    if not driveTo(part, over, active) then return false end
    if not driveTo(part, down, active) then return false end
    return true
end

local function runSweep(opts)
    local state = states[opts.mode]
    local folder = opts.getFolder()
    if not folder then
        notify(opts.label, "Ordner nicht gefunden")
        return
    end
    local part = getVehiclePart()
    if not part then
        notify(opts.label, "kein Fahrzeug - erst einsteigen")
        return
    end
    state.startPos = part.Position
    local searchFails = 0

    while opts.isActive() do
        while paused and opts.isActive() do task.wait(0.2) end
        if not opts.isActive() then break end

        part = getVehiclePart() or part
        folder = opts.getFolder() or folder
        if not part or not part.Parent then
            notify(opts.label, "Fahrzeug weg - warte")
            task.wait(1)
            continue
        end

        local now = os.clock()
        local list = {}
        local seen = {}

        for _, child in ipairs(folder:GetChildren()) do
            local p = child:IsA("BasePart") and child or child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart", true)
            if p then
                recordKnown(state, p.Position)
                local key = opts.key(child, p)
                if not state.visited[key] and (state.skipUntil[key] or 0) < now and not seen[key] then
                    seen[key] = true
                    table.insert(list, {obj = child, part = p, key = key, dist = (p.Position - part.Position).Magnitude})
                end
            end
        end
        table.sort(list, function(a, b) return a.dist < b.dist end)

        local target = list[1]
        if target then
            searchFails = 0
            notify(opts.label, target.obj.Name .. " (" .. math.floor(target.dist) .. "m) offen " .. #list)
            opts.move(part, target.part.Position, opts.isActive)
            local t0 = os.clock()
            while opts.isActive() and not paused and os.clock() - t0 < opts.settle() do
                task.wait(0.05)
            end
            state.visited[target.key] = true
            if target.part.Parent then
                state.tries[target.key] = (state.tries[target.key] or 0) + 1
                if state.tries[target.key] < opts.retryLimit then
                    state.visited[target.key] = nil
                    state.skipUntil[target.key] = os.clock() + 6
                end
            end
            task.wait(0.05)
        else
            local anchor = part.Position
            local pt = nextSearchPoint(state, anchor)
            if pt then
                searchFails += 1
                notify(opts.label, "suche Gelaende " .. searchFails)
                opts.move(part, pt, opts.isActive)
                task.wait(0.2)
            else
                searchFails += 1
            end

            if not pt or searchFails > 90 then
                if opts.loop then
                    notify(opts.label, "Runde durch - Neustart")
                    resetState(state)
                    state.startPos = part.Position
                    searchFails = 0
                    task.wait(6)
                else
                    local seenCount = 0
                    for _ in pairs(state.visited) do seenCount += 1 end
                    notify(opts.label, "fertig - " .. seenCount .. " abgehakt, nichts mehr auffindbar")
                    return
                end
            end
        end
    end
end

local function startCookies()
    if collecting then return end
    collecting = true
    resetState(states.Keks)
    notify("Kekse", "start")
    task.spawn(function()
        runSweep({
            mode = "Keks",
            label = "Keks",
            getFolder = findCookieFolder,
            key = cookieKey,
            move = tpTo,
            settle = function() return cookieWait end,
            retryLimit = 3,
            loop = false,
            isActive = function() return collecting end
        })
        collecting = false
        notify("Kekse", "beendet")
    end)
end

local function startFarm()
    if farming then return end
    farming = true
    resetState(states.Schnee)
    notify("Schnee", "start")
    task.spawn(function()
        runSweep({
            mode = "Schnee",
            label = "Schnee",
            getFolder = findSnowmanFolder,
            key = snowKey,
            move = flyTo,
            settle = function() return waitTime end,
            retryLimit = 2,
            loop = true,
            isActive = function() return farming end
        })
        farming = false
        notify("Schnee", "beendet")
    end)
end

Tab:CreateParagraph({Title = "Xmas Farm", Content = "Einsteigen. Kekse per TP, Schnee per Flug. Anti-AFK und Network-Pause-Killer laufen automatisch."})

Tab:CreateSlider({
    Name = "Wartezeit Schnee",
    Range = {0.5, 20},
    Increment = 0.5,
    CurrentValue = 10,
    Callback = function(v) waitTime = v end
})

Tab:CreateSlider({
    Name = "Wartezeit Keks",
    Range = {0.05, 2},
    Increment = 0.05,
    CurrentValue = 0.25,
    Callback = function(v) cookieWait = v end
})

Tab:CreateSlider({
    Name = "TP Versatz",
    Range = {0, 20},
    Increment = 1,
    CurrentValue = 5,
    Callback = function(v) tpOffset = v end
})

Tab:CreateSlider({
    Name = "TP Pause",
    Range = {0.02, 0.6},
    Increment = 0.02,
    CurrentValue = 0.1,
    Callback = function(v) tpSettle = v end
})

Tab:CreateSlider({
    Name = "Ausweichweite",
    Range = {20, 150},
    Increment = 5,
    CurrentValue = 55,
    Callback = function(v) detourLen = v end
})

Tab:CreateSlider({
    Name = "Suchabstand",
    Range = {60, 300},
    Increment = 10,
    CurrentValue = 120,
    Callback = function(v) searchStep = v end
})

Tab:CreateSlider({
    Name = "Suchradius",
    Range = {300, 2500},
    Increment = 50,
    CurrentValue = 900,
    Callback = function(v) searchMax = v end
})

Tab:CreateSlider({
    Name = "Hoehe",
    Range = {40, 500},
    Increment = 10,
    CurrentValue = 300,
    Callback = function(v) height = v end
})

Tab:CreateSlider({
    Name = "Fly Speed",
    Range = {90, 800},
    Increment = 10,
    CurrentValue = 500,
    Callback = function(v) flySpeed = v end
})

local function playerNames()
    local list = {"Niemand"}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(list, plr.Name)
        end
    end
    return list
end

local dropdown = Tab:CreateDropdown({
    Name = "Spieler",
    Options = playerNames(),
    CurrentOption = {"Niemand"},
    Callback = function(opt)
        selectedPlayer = type(opt) == "table" and opt[1] or opt
    end
})

Tab:CreateButton({
    Name = "Liste aktualisieren",
    Callback = function()
        pcall(function() dropdown:Refresh(playerNames()) end)
    end
})

local function approach(part, getTarget)
    local targetPos = nil
    local t0 = os.clock()
    while not targetPos and os.clock() - t0 < 20 and part.Parent do
        targetPos = getTarget()
        RunService.Heartbeat:Wait()
    end
    if not targetPos then return false end
    local start = part.Position
    local up = Vector3.new(start.X, math.max(start.Y, targetPos.Y) + height, start.Z)
    local over = Vector3.new(targetPos.X, up.Y, targetPos.Z)
    local down = Vector3.new(targetPos.X, targetPos.Y, targetPos.Z)
    if not driveTo(part, up, function() return true end) then return false end
    local live = getTarget() or down
    over = Vector3.new(live.X, up.Y, live.Z)
    down = live
    if not driveTo(part, over, function() return true end) then return false end
    if not driveTo(part, down, function() return true end) then return false end
    return true
end

Tab:CreateButton({
    Name = "Zu Spieler und Farm",
    Callback = function()
        if selectedPlayer == "Niemand" then
            notify("Spieler", "erst auswaehlen")
            return
        end
        task.spawn(function()
            local part = getVehiclePart()
            if not part then
                notify("Auto", "steig zuerst ein")
                return
            end
            local function targetPos()
                local target = Players:FindFirstChild(selectedPlayer)
                local char = target and target.Character
                local tr = char and char:FindFirstChild("HumanoidRootPart")
                if tr then
                    requestStream(tr.Position)
                    return tr.Position + Vector3.new(0, 12, 0)
                end
                return nil
            end
            if not approach(part, targetPos) then
                notify("Spieler", "abgebrochen")
                return
            end
            notify("Angekommen", "warte auf Auto")
            local t0 = os.clock()
            while os.clock() - t0 < 60 do
                local target = Players:FindFirstChild(selectedPlayer)
                local char = target and target.Character
                local th = char and char:FindFirstChildOfClass("Humanoid")
                if th and th.SeatPart and getVehiclePart() then
                    startFarm()
                    return
                end
                task.wait(0.4)
            end
            notify("Spieler", "nicht im Auto")
        end)
    end
})

Tab:CreateToggle({
    Name = "Schnee Farm",
    CurrentValue = false,
    Callback = function(v)
        if v then
            startFarm()
        else
            farming = false
            notify("Schnee", "aus")
        end
    end
})

Tab:CreateToggle({
    Name = "Kekse sammeln",
    CurrentValue = false,
    Callback = function(v)
        if v then
            startCookies()
        else
            collecting = false
            notify("Kekse", "aus")
        end
    end
})

Tab:CreateToggle({
    Name = "Pause",
    CurrentValue = false,
    Callback = function(v)
        paused = v
        notify("Pause", v and "an" or "aus")
    end
})

Tab:CreateButton({
    Name = "Merker zuruecksetzen",
    Callback = function()
        resetState(states.Keks)
        resetState(states.Schnee)
        notify("Merker", "geleert")
    end
})

Tab:CreateButton({
    Name = "Status",
    Callback = function()
        local function count(state)
            local v = 0
            for _ in pairs(state.visited) do v += 1 end
            return v
        end
        local part = getVehiclePart()
        notify("Status", "Kekse " .. count(states.Keks) .. " | Schnee " .. count(states.Schnee) .. " besucht | Auto " .. (part and "ja" or "nein"))
    end
})

notify("Xmas Farm", "geladen")
print("Xmas Farm geladen")