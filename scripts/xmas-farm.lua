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
local TycoonsFolder = workspace:WaitForChild("Tycoons", 20)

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
local TycoonTab = Window:CreateTab("Tycoon")
local DriveTab = Window:CreateTab("Fahren")

local farming = false
local collecting = false
local building = false
local driving = false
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

local espOn = false
local espNames = true
local espDist = 900

local selectedSlot = "Niemand"
local buildWait = 1
local buildRetries = 3

local driveOn = false
local driveStart = Vector3.new(2938, 799, 2598)
local driveEnd = Vector3.new(3125, 799, 3992)
local driveBase = 60
local driveAccel = 45
local driveMax = 450
local driveStopDist = 60
local driveBackOffset = 25
local tweenSpeed = 1200
local tweenMaxTime = 2.5

local function notify(t, c)
    pcall(function() Rayfield:Notify({Title = t, Content = tostring(c), Duration = 3}) end)
    print("[Farm]", t, c)
end

local function getRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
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

local function getSubject()
    return getRoot() or getVehiclePart()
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

local function partOf(child)
    if child:IsA("BasePart") then return child end
    return child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart", true)
end

local function requestStream(pos)
    pcall(function()
        if LocalPlayer.RequestStreamAroundAsync then
            LocalPlayer:RequestStreamAroundAsync(pos)
        end
    end)
end

local function tpTo(part, targetPos, active)
    requestStream(targetPos)
    if tpSettle > 0 then task.wait(tpSettle) end
    if active and not active() then return false end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local veh = getVehiclePart()

    local cf = CFrame.new(targetPos + Vector3.new(0, tpOffset + (veh and 2 or 3), 0))

    if part and part.Parent then
        pcall(function()
            part.AssemblyLinearVelocity = Vector3.zero
            part.AssemblyAngularVelocity = Vector3.zero
        end)
        if not root or part ~= root then
            pcall(function()
                part:SetNetworkOwner(LocalPlayer)
            end)
        end
    end

    if hum and hum.Sit and veh then
        pcall(function() veh.CFrame = cf end)
    end

    local done = pcall(function()
        if root then
            root.CFrame = cf
            root.AssemblyLinearVelocity = Vector3.zero
        elseif part then
            part.CFrame = cf
        end
    end)

    task.wait(0.05)
    if root then
        pcall(function() root.AssemblyLinearVelocity = Vector3.zero end)
    end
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

local espEntries = {}

local function clearEsp()
    for p, e in pairs(espEntries) do
        pcall(function() e.hl:Destroy() end)
        pcall(function() e.bg:Destroy() end)
        espEntries[p] = nil
    end
end

local function updateEsp()
    local folder = findCookieFolder()
    local subject = getSubject()
    local origin = subject and subject.Position or Vector3.zero
    local seen = {}

    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            local p = partOf(child)
            if p then
                seen[p] = true
                local e = espEntries[p]
                if not e then
                    local hl = Instance.new("Highlight")
                    hl.Adornee = p
                    hl.FillColor = Color3.fromRGB(255, 190, 60)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.7
                    hl.OutlineTransparency = 0
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = p

                    local bg = Instance.new("BillboardGui")
                    bg.Size = UDim2.new(0, 150, 0, 30)
                    bg.StudsOffset = Vector3.new(0, 3, 0)
                    bg.AlwaysOnTop = true
                    bg.MaxDistance = espDist
                    bg.Parent = p

                    local txt = Instance.new("TextLabel")
                    txt.BackgroundTransparency = 1
                    txt.Size = UDim2.fromScale(1, 1)
                    txt.Font = Enum.Font.GothamBold
                    txt.TextScaled = true
                    txt.TextColor3 = Color3.fromRGB(255, 235, 130)
                    txt.TextStrokeTransparency = 0.4
                    txt.Parent = bg

                    e = {hl = hl, bg = bg, txt = txt}
                    espEntries[p] = e
                end
                local d = math.floor((p.Position - origin).Magnitude)
                e.hl.Enabled = true
                e.bg.Enabled = espNames
                e.bg.MaxDistance = espDist
                e.txt.Text = "Keks " .. child.Name .. " (" .. d .. "m)"
            end
        end
    end

    for p, e in pairs(espEntries) do
        if not seen[p] or not p.Parent then
            pcall(function() e.hl:Destroy() end)
            pcall(function() e.bg:Destroy() end)
            espEntries[p] = nil
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.5)
        if espOn then
            pcall(updateEsp)
        end
    end
end)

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

local buildState = {tries = {}, skipUntil = {}}

local function resetState(state)
    state.visited = {}
    state.tries = {}
    state.skipUntil = {}
    state.swept = {}
end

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

local function runSweep(opts)
    local state = states[opts.mode]
    local folder = opts.getFolder()
    if not folder then
        notify(opts.label, "Ordner nicht gefunden")
        return
    end
    local part = opts.subject()
    if not part then
        notify(opts.label, opts.noSubject)
        return
    end
    state.startPos = part.Position
    local searchFails = 0

    while opts.isActive() do
        while (paused or building or driving) and opts.isActive() do task.wait(0.2) end
        if not opts.isActive() then break end

        part = opts.subject() or part
        folder = opts.getFolder() or folder
        if not part or not part.Parent then
            notify(opts.label, "Ziel weg - warte")
            task.wait(1)
            continue
        end

        local now = os.clock()
        local list = {}
        local seen = {}

        for _, child in ipairs(folder:GetChildren()) do
            local p = partOf(child)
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
            while opts.isActive() and not paused and not building and not driving and os.clock() - t0 < opts.settle() do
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

local function stopOthers()
    farming = false
    collecting = false
    building = false
end

local function startCookies()
    if collecting then return end
    stopOthers()
    driving = false
    collecting = true
    resetState(states.Keks)
    notify("Kekse", "start - ohne Auto")
    task.spawn(function()
        runSweep({
            mode = "Keks",
            label = "Keks",
            getFolder = findCookieFolder,
            subject = getSubject,
            noSubject = "Charakter nicht geladen",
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
    stopOthers()
    driving = false
    farming = true
    resetState(states.Schnee)
    notify("Schnee", "start")
    task.spawn(function()
        runSweep({
            mode = "Schnee",
            label = "Schnee",
            getFolder = findSnowmanFolder,
            subject = getVehiclePart,
            noSubject = "kein Fahrzeug - erst einsteigen",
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

local function slotNames()
    local list = {"Niemand"}
    if TycoonsFolder then
        for _, c in ipairs(TycoonsFolder:GetChildren()) do
            table.insert(list, c.Name)
        end
    end
    return list
end

local function ownerMarkers(slot)
    local names = {}
    for _, d in ipairs(slot:GetDescendants()) do
        local n = string.lower(d.Name)
        if d:IsA("StringValue") and string.find(n, "owner") then
            table.insert(names, d.Value)
        elseif d:IsA("ObjectValue") and string.find(n, "owner") and d.Value then
            table.insert(names, d.Value.Name)
        elseif d:IsA("TextLabel") and d.Text ~= "" then
            table.insert(names, d.Text)
        end
    end
    return names
end

local function findMySlot()
    if not TycoonsFolder then return nil end
    local me = string.lower(LocalPlayer.Name)
    local display = string.lower(LocalPlayer.DisplayName)

    for _, slot in ipairs(TycoonsFolder:GetChildren()) do
        for _, n in ipairs(ownerMarkers(slot)) do
            local low = string.lower(n)
            if string.find(low, me, 1, true) or string.find(low, display, 1, true) then
                return slot.Name
            end
        end
    end

    local root = getRoot()
    if not root then return nil end
    local best, bestD = nil, math.huge
    for _, slot in ipairs(TycoonsFolder:GetChildren()) do
        local p = partOf(slot)
        if p then
            local d = (p.Position - root.Position).Magnitude
            if d < bestD then
                bestD = d
                best = slot.Name
            end
        end
    end
    return best
end

local function findPurchases(slot)
    if not slot then return nil end
    local keys = {"Purchases", "Purchasables", "Items", "Buyables", "Upgrades"}

    local function deep(container, depth)
        if depth > 4 then return nil end
        for _, k in ipairs(keys) do
            local direct = container:FindFirstChild(k)
            if direct then return direct end
        end
        for _, c in ipairs(container:GetChildren()) do
            if c:IsA("Model") or c:IsA("Folder") then
                local r = deep(c, depth + 1)
                if r then return r end
            end
        end
        return nil
    end

    local dealer = slot:FindFirstChild("Dealership")
    local hit = dealer and deep(dealer, 0)
    if hit then return hit end
    return deep(slot, 0)
end

local function findButton(model)
    local tb = model:FindFirstChild("TycoonButton")
    if tb then
        local b = tb:FindFirstChild("Button")
        if b and b:IsA("BasePart") then return b end
        local d = tb:FindFirstChildWhichIsA("BasePart", true)
        if d then return d end
    end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") and string.find(string.lower(d.Name), "button") then
            return d
        end
    end
    return nil
end

local function isLocked(model)
    for _, d in ipairs(model:GetDescendants()) do
        local n = string.lower(d.Name)
        if n == "locked" or n == "lock" or n == "padlock" then
            if d:IsA("BoolValue") and d.Value then return true end
            if d:IsA("BasePart") and d.Transparency < 1 then return true end
            if d:IsA("Model") or d:IsA("Folder") then return true end
        end
    end
    return false
end

local function isOwned(model)
    for _, d in ipairs(model:GetDescendants()) do
        local n = string.lower(d.Name)
        if n == "owned" or n == "purchased" or n == "unlocked" or n == "bought" then
            if d:IsA("BoolValue") and d.Value then return true end
        end
    end
    return false
end

local function runBuild()
    local passes = 0
    local empty = 0

    while building do
        while (paused or driving) and building do task.wait(0.2) end
        if not building then break end

        local root = getRoot()
        local slot = TycoonsFolder and TycoonsFolder:FindFirstChild(selectedSlot)
        if not root then
            notify("Bau", "Charakter fehlt")
            task.wait(1)
            continue
        end
        if not slot then
            notify("Bau", "Slot nicht gefunden")
            task.wait(1)
            continue
        end

        local purchases = findPurchases(slot)
        if not purchases then
            notify("Bau", "kein Purchases-Ordner")
            task.wait(1)
            continue
        end

        local now = os.clock()
        local list = {}
        for _, model in ipairs(purchases:GetChildren()) do
            if not isOwned(model) and not isLocked(model) then
                local btn = findButton(model)
                if btn and (buildState.skipUntil[model.Name] or 0) < now then
                    table.insert(list, {model = model, btn = btn, dist = (btn.Position - root.Position).Magnitude})
                end
            end
        end
        table.sort(list, function(a, b) return a.dist < b.dist end)

        if #list == 0 then
            empty += 1
            notify("Bau", "nichts offen - scanne weiter (" .. empty .. ")")
            if empty % 5 == 0 then
                buildState.skipUntil = {}
            end
            task.wait(1)
        else
            empty = 0
            passes += 1
            notify("Bau", "Durchgang " .. passes .. " - " .. #list .. " offen")
            for i, t in ipairs(list) do
                if not building then break end
                while (paused or driving) and building do task.wait(0.2) end
                if t.btn.Parent then
                    notify("Bau", i .. "/" .. #list .. " - " .. t.model.Name)
                    tpTo(root, t.btn.Position, function() return building end)
                    local t0 = os.clock()
                    while building and not paused and not driving and os.clock() - t0 < buildWait do
                        task.wait(0.05)
                    end
                    if not isOwned(t.model) then
                        buildState.tries[t.model.Name] = (buildState.tries[t.model.Name] or 0) + 1
                        if buildState.tries[t.model.Name] >= buildRetries then
                            buildState.skipUntil[t.model.Name] = os.clock() + 20
                        end
                    else
                        buildState.tries[t.model.Name] = 0
                    end
                    task.wait(0.1)
                end
            end
        end
        task.wait(0.2)
    end
end

local function startBuild()
    if building then return end
    stopOthers()
    driving = false
    building = true
    buildState.tries = {}
    buildState.skipUntil = {}
    notify("Bau", "start in " .. selectedSlot)
    task.spawn(function()
        runBuild()
        building = false
        notify("Bau", "beendet")
    end)
end

local function tweenTeleport(part, targetPos, active, duration)
    if not part or not part.Parent then return false end
    requestStream(targetPos)
    if tpSettle > 0 then task.wait(tpSettle) end
    if active and not active() then return false end

    pcall(function() part:SetNetworkOwner(LocalPlayer) end)
    pcall(function()
        part.AssemblyLinearVelocity = Vector3.zero
        part.AssemblyAngularVelocity = Vector3.zero
    end)

    local startCF = part.CFrame
    local root = getRoot()
    local rootOff = root and (root.Position - part.Position) or nil
    local goalCF = CFrame.new(targetPos) * (startCF - startCF.Position)
    local dist = (targetPos - startCF.Position).Magnitude
    local dur = duration or math.clamp(dist / math.max(tweenSpeed, 1), 0.08, tweenMaxTime)
    local t0 = os.clock()

    while part.Parent do
        if active and not active() then return false end
        local a = math.clamp((os.clock() - t0) / dur, 0, 1)
        local e = a * a * (3 - 2 * a)
        local cf = startCF:Lerp(goalCF, e)
        pcall(function()
            part.CFrame = cf
            part.AssemblyLinearVelocity = Vector3.zero
            part.AssemblyAngularVelocity = Vector3.zero
        end)
        if root and root.Parent and rootOff then
            pcall(function()
                root.CFrame = cf + rootOff
                root.AssemblyLinearVelocity = Vector3.zero
            end)
        end
        if a >= 1 then break end
        RunService.Heartbeat:Wait()
    end

    pcall(function()
        part.CFrame = goalCF
        part.AssemblyLinearVelocity = Vector3.zero
        part.AssemblyAngularVelocity = Vector3.zero
    end)
    if root and root.Parent and rootOff then
        pcall(function()
            root.CFrame = goalCF + rootOff
            root.AssemblyLinearVelocity = Vector3.zero
        end)
    end
    return true
end

local function tpVehicleTo(pos, active, duration)
    local part = getVehiclePart()
    if not part then return nil end
    if not tweenTeleport(part, pos, active, duration) then return nil end
    return getVehiclePart() or part
end

local function runDrive()
    local dir = Vector3.new(driveEnd.X - driveStart.X, 0, driveEnd.Z - driveStart.Z)
    if dir.Magnitude < 1 then dir = Vector3.new(0, 0, 1) end
    dir = dir.Unit

    while driveOn do
        while paused and driveOn do task.wait(0.2) end
        if not driveOn then break end

        local part = getVehiclePart()
        if not part then
            notify("Fahren", "kein Fahrzeug - erst einsteigen")
            task.wait(1.5)
            continue
        end

        local back = driveStart - dir * driveBackOffset
        back = back + Vector3.new(math.random(-15, 15), 0, math.random(-15, 15))
        part = tpVehicleTo(back, function() return driveOn end) or part
        notify("Fahren", "Start erreicht - beschleunige")

        local speed = driveBase
        local last = os.clock()
        local laneStart = os.clock()
        local stuckPos = part.Position
        local stuckAt = os.clock()
        local nudges = 0

        while driveOn and part.Parent do
            if paused then task.wait(0.15) continue end
            local now = os.clock()
            local dt = math.max(now - last, 0.001)
            last = now

            speed = math.min(driveMax, speed + driveAccel * dt)

            local pos = part.Position
            local fixed = Vector3.new(pos.X, driveStart.Y, pos.Z)
            local toEnd = (fixed - driveEnd).Magnitude
            if toEnd < driveStopDist then
                notify("Fahren", "Ziel erreicht - zurueck")
                break
            end
            if now - laneStart > 45 then
                notify("Fahren", "Zeitlimit - zurueck")
                break
            end

            if (pos - stuckPos).Magnitude < 2.5 then
                if now - stuckAt > 1.2 then
                    nudges += 1
                    if nudges > 8 then
                        notify("Fahren", "haengt - zurueck")
                        break
                    end
                    local up = Vector3.new(0, 30, 0)
                    tpVehicleTo(pos + up + dir * 20, function() return driveOn end, 0.25)
                    part = getVehiclePart() or part
                    stuckPos = part.Position
                    stuckAt = os.clock()
                end
            else
                stuckPos = pos
                stuckAt = os.clock()
            end

            local vel = dir * speed + Vector3.new(0, (driveStart.Y - pos.Y) * 4, 0)
            pcall(function()
                part.AssemblyLinearVelocity = vel
                part.AssemblyAngularVelocity = Vector3.zero
            end)
            RunService.Heartbeat:Wait()
        end

        pcall(function()
            part.AssemblyLinearVelocity = Vector3.zero
            part.AssemblyAngularVelocity = Vector3.zero
        end)
        task.wait(0.15)
    end
end

local function startDrive()
    if driveOn then return end
    stopOthers()
    driveOn = true
    notify("Fahren", "start")
    task.spawn(function()
        runDrive()
        driveOn = false
        notify("Fahren", "beendet")
    end)
end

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

Tab:CreateParagraph({Title = "Xmas Farm", Content = "Kekse per TP ohne Auto, Schnee per Fahrzeug. ESP zeigt Kekse mit Nummer und Entfernung."})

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
    Name = "ESP Distanz",
    Range = {100, 3000},
    Increment = 50,
    CurrentValue = 900,
    Callback = function(v) espDist = v end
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
    Name = "Keks ESP",
    CurrentValue = false,
    Callback = function(v)
        espOn = v
        if v then
            pcall(updateEsp)
        else
            clearEsp()
        end
    end
})

Tab:CreateToggle({
    Name = "Keks Namen",
    CurrentValue = true,
    Callback = function(v) espNames = v end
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
        buildState.tries = {}
        buildState.skipUntil = {}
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
        local n = 0
        for _ in pairs(espEntries) do n += 1 end
        local root = getRoot()
        notify("Status", "Kekse " .. count(states.Keks) .. " | Schnee " .. count(states.Schnee) .. " | ESP " .. n .. " | Char " .. (root and "da" or "fehlt"))
    end
})

TycoonTab:CreateParagraph({Title = "Auto Build", Content = "Erst eigenen Slot suchen, Slot auswaehlen, dann Auto Build an. Arbeitet alle offenen Purchases nach Entfernung ab und scannt dauernd neu."})

local slotDropdown = TycoonTab:CreateDropdown({
    Name = "Tycoon Slot",
    Options = slotNames(),
    CurrentOption = {"Niemand"},
    Callback = function(opt)
        selectedSlot = type(opt) == "table" and opt[1] or opt
    end
})

TycoonTab:CreateButton({
    Name = "Slots aktualisieren",
    Callback = function()
        pcall(function() slotDropdown:Refresh(slotNames()) end)
    end
})

TycoonTab:CreateButton({
    Name = "Mein Slot suchen",
    Callback = function()
        local found = findMySlot()
        if not found then
            notify("Slot", "nicht erkannt - selbst waehlen")
            return
        end
        selectedSlot = found
        pcall(function() slotDropdown:Set(found) end)
        notify("Slot", "gewaehlt: " .. found)
    end
})

TycoonTab:CreateButton({
    Name = "Zum Tycoon tp",
    Callback = function()
        local slot = TycoonsFolder and TycoonsFolder:FindFirstChild(selectedSlot)
        local root = getRoot()
        if not slot then
            notify("Tycoon", "kein Slot gewaehlt")
            return
        end
        if not root then
            notify("Tycoon", "Charakter fehlt")
            return
        end
        local p = partOf(slot)
        if not p then
            notify("Tycoon", "kein Ziel im Slot")
            return
        end
        tpTo(root, p.Position, function() return true end)
        notify("Tycoon", "hin getp")
    end
})

TycoonTab:CreateSlider({
    Name = "Bau Wartezeit",
    Range = {0.2, 5},
    Increment = 0.1,
    CurrentValue = 1,
    Callback = function(v) buildWait = v end
})

TycoonTab:CreateSlider({
    Name = "Versuche bis Pause",
    Range = {1, 8},
    Increment = 1,
    CurrentValue = 3,
    Callback = function(v) buildRetries = v end
})

TycoonTab:CreateToggle({
    Name = "Auto Build",
    CurrentValue = false,
    Callback = function(v)
        if v then
            if selectedSlot == "Niemand" then
                notify("Bau", "erst Slot waehlen")
                return
            end
            startBuild()
        else
            building = false
            notify("Bau", "aus")
        end
    end
})

TycoonTab:CreateButton({
    Name = "Offene Purchases zaehlen",
    Callback = function()
        local slot = TycoonsFolder and TycoonsFolder:FindFirstChild(selectedSlot)
        local purchases = findPurchases(slot)
        if not purchases then
            notify("Bau", "kein Purchases-Ordner")
            return
        end
        local total, offen = 0, 0
        for _, model in ipairs(purchases:GetChildren()) do
            total += 1
            if not isOwned(model) and not isLocked(model) and findButton(model) then
                offen += 1
            end
        end
        notify("Bau", offen .. " offen / " .. total .. " gesamt")
    end
})

local driveOk, driveErr = pcall(function()
    DriveTab:CreateParagraph({Title = "Auto Drive", Content = "Start und Ziel per Slider setzen, einsteigen, Toggle an. Das Auto wird weich per Tween an den Start gesetzt, vorne immer schneller und kurz vor Ziel zurueck."})

    local startX, startY, startZ, endX, endY, endZ

    startX = DriveTab:CreateSlider({
        Name = "Start X",
        Range = {-6000, 6000},
        Increment = 1,
        CurrentValue = math.floor(driveStart.X),
        Callback = function(v) driveStart = Vector3.new(v, driveStart.Y, driveStart.Z) end
    })

    startY = DriveTab:CreateSlider({
        Name = "Start Y",
        Range = {-500, 2000},
        Increment = 1,
        CurrentValue = math.floor(driveStart.Y),
        Callback = function(v) driveStart = Vector3.new(driveStart.X, v, driveStart.Z) end
    })

    startZ = DriveTab:CreateSlider({
        Name = "Start Z",
        Range = {-6000, 6000},
        Increment = 1,
        CurrentValue = math.floor(driveStart.Z),
        Callback = function(v) driveStart = Vector3.new(driveStart.X, driveStart.Y, v) end
    })

    endX = DriveTab:CreateSlider({
        Name = "Ziel X",
        Range = {-6000, 6000},
        Increment = 1,
        CurrentValue = math.floor(driveEnd.X),
        Callback = function(v) driveEnd = Vector3.new(v, driveEnd.Y, driveEnd.Z) end
    })

    endY = DriveTab:CreateSlider({
        Name = "Ziel Y",
        Range = {-500, 2000},
        Increment = 1,
        CurrentValue = math.floor(driveEnd.Y),
        Callback = function(v) driveEnd = Vector3.new(driveEnd.X, v, driveEnd.Z) end
    })

    endZ = DriveTab:CreateSlider({
        Name = "Ziel Z",
        Range = {-6000, 6000},
        Increment = 1,
        CurrentValue = math.floor(driveEnd.Z),
        Callback = function(v) driveEnd = Vector3.new(driveEnd.X, driveEnd.Y, v) end
    })

    DriveTab:CreateButton({
        Name = "Aktuelle Position als Start",
        Callback = function()
            local part = getVehiclePart() or getRoot()
            if not part then
                notify("Fahren", "kein Ziel gefunden")
                return
            end
            local p = part.Position
            driveStart = p
            pcall(function() startX:Set(math.floor(p.X)) end)
            pcall(function() startY:Set(math.floor(p.Y)) end)
            pcall(function() startZ:Set(math.floor(p.Z)) end)
            notify("Fahren", "Start gesetzt")
        end
    })

    DriveTab:CreateButton({
        Name = "Aktuelle Position als Ziel",
        Callback = function()
            local part = getVehiclePart() or getRoot()
            if not part then
                notify("Fahren", "kein Ziel gefunden")
                return
            end
            local p = part.Position
            driveEnd = p
            pcall(function() endX:Set(math.floor(p.X)) end)
            pcall(function() endY:Set(math.floor(p.Y)) end)
            pcall(function() endZ:Set(math.floor(p.Z)) end)
            notify("Fahren", "Ziel gesetzt")
        end
    })

    DriveTab:CreateButton({
        Name = "Werte anzeigen",
        Callback = function()
            notify("Fahren", "Start " .. math.floor(driveStart.X) .. ", " .. math.floor(driveStart.Y) .. ", " .. math.floor(driveStart.Z))
            notify("Fahren", "Ziel " .. math.floor(driveEnd.X) .. ", " .. math.floor(driveEnd.Y) .. ", " .. math.floor(driveEnd.Z))
        end
    })

    DriveTab:CreateSlider({
        Name = "Starttempo",
        Range = {10, 200},
        Increment = 5,
        CurrentValue = 60,
        Callback = function(v) driveBase = v end
    })

    DriveTab:CreateSlider({
        Name = "Beschleunigung",
        Range = {5, 200},
        Increment = 5,
        CurrentValue = 45,
        Callback = function(v) driveAccel = v end
    })

    DriveTab:CreateSlider({
        Name = "Max Tempo",
        Range = {100, 900},
        Increment = 10,
        CurrentValue = 450,
        Callback = function(v) driveMax = v end
    })

    DriveTab:CreateSlider({
        Name = "Rueck-TP Abstand",
        Range = {40, 300},
        Increment = 10,
        CurrentValue = 60,
        Callback = function(v) driveStopDist = v end
    })

    DriveTab:CreateSlider({
        Name = "Start-Versatz",
        Range = {0, 100},
        Increment = 5,
        CurrentValue = 25,
        Callback = function(v) driveBackOffset = v end
    })

    DriveTab:CreateSlider({
        Name = "Tween Tempo",
        Range = {200, 4000},
        Increment = 100,
        CurrentValue = 1200,
        Callback = function(v) tweenSpeed = v end
    })

    DriveTab:CreateSlider({
        Name = "Tween Max Dauer",
        Range = {0.5, 8},
        Increment = 0.5,
        CurrentValue = 2.5,
        Callback = function(v) tweenMaxTime = v end
    })

    DriveTab:CreateToggle({
        Name = "Auto Drive",
        CurrentValue = false,
        Callback = function(v)
            if v then
                startDrive()
            else
                driveOn = false
                notify("Fahren", "aus")
            end
        end
    })

    DriveTab:CreateButton({
        Name = "Zum Start tween",
        Callback = function()
            local part = tpVehicleTo(driveStart)
            if part then
                notify("Fahren", "zum Start getweent")
            else
                notify("Fahren", "kein Fahrzeug")
            end
        end
    })

    DriveTab:CreateButton({
        Name = "Zum Ziel tween",
        Callback = function()
            local part = tpVehicleTo(driveEnd)
            if part then
                notify("Fahren", "zum Ziel getweent")
            else
                notify("Fahren", "kein Fahrzeug")
            end
        end
    })
end)

if not driveOk then
    notify("Fahren", "Tab Fehler: " .. tostring(driveErr))
end

notify("Xmas Farm", "geladen")
print("Xmas Farm geladen")