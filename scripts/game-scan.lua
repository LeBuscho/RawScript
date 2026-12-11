if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local BATCH_SIZE = 400
local SCAN_DELAY = 0.02

local SERVICES = {
    "Workspace", "ReplicatedStorage", "ReplicatedFirst",
    "StarterGui", "StarterPack", "StarterPlayer",
    "Lighting", "SoundService", "Teams", "TextChatService", "Chat",
}

local scanning = false
local scanResults = {}
local scannedCount = 0

local gui = Instance.new("ScreenGui")
gui.Name = "GameScannerGUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 620, 0, 440)
main.Position = UDim2.new(0.5, -310, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 36)
title.Position = UDim2.new(0, 10, 0, 5)
title.BackgroundTransparency = 1
title.Text = "Game Scanner"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 24)
status.Position = UDim2.new(0, 10, 0, 43)
status.BackgroundTransparency = 1
status.Text = "Bereit"
status.TextColor3 = Color3.fromRGB(190, 190, 200)
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local progressBack = Instance.new("Frame")
progressBack.Size = UDim2.new(1, -20, 0, 8)
progressBack.Position = UDim2.new(0, 10, 0, 70)
progressBack.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
progressBack.BorderSizePixel = 0
progressBack.Parent = main

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.new(0, 0, 1, 0)
progressFill.BackgroundColor3 = Color3.fromRGB(70, 150, 255)
progressFill.BorderSizePixel = 0
progressFill.Parent = progressBack

local output = Instance.new("TextBox")
output.Size = UDim2.new(1, -20, 1, -160)
output.Position = UDim2.new(0, 10, 0, 90)
output.BackgroundColor3 = Color3.fromRGB(17, 17, 23)
output.TextColor3 = Color3.fromRGB(220, 220, 230)
output.Font = Enum.Font.Code
output.TextSize = 12
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.ClearTextOnFocus = false
output.MultiLine = true
output.TextWrapped = false
output.Text = "Scan speichert alles. Die Box zeigt nur eine Vorschau, damit es nicht abbricht."
output.Parent = main
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 6)

local function createButton(text, pos, size, color)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = color or Color3.fromRGB(50, 105, 190)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.BorderSizePixel = 0
    b.Parent = main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local scanButton = createButton("Scan starten", UDim2.new(0, 10, 1, -58), UDim2.new(0, 145, 0, 38))
local copyButton = createButton("Alles kopieren", UDim2.new(0, 165, 1, -58), UDim2.new(0, 145, 0, 38))
local clearButton = createButton("Leeren", UDim2.new(0, 320, 1, -58), UDim2.new(0, 110, 0, 38))
local closeButton = createButton("Schliessen", UDim2.new(1, -120, 1, -58), UDim2.new(0, 110, 0, 38), Color3.fromRGB(160, 55, 55))

local function getFullPath(instance)
    local parts = {}
    local current = instance
    local n = 0
    while current and current ~= game and n < 40 do
        table.insert(parts, 1, current.Name)
        current = current.Parent
        n += 1
    end
    return "game." .. table.concat(parts, ".")
end

local function describeInstance(instance)
    local lines = {
        "Name: " .. instance.Name,
        "Class: " .. instance.ClassName,
        "Path: " .. getFullPath(instance),
    }
    local ok, attrs = pcall(function() return instance:GetAttributes() end)
    if ok and attrs then
        local bits = {}
        for name, value in pairs(attrs) do
            table.insert(bits, tostring(name) .. "=" .. tostring(value))
        end
        if #bits > 0 then
            table.sort(bits)
            table.insert(lines, "Attributes: " .. table.concat(bits, ", "))
        end
    end
    if instance:IsA("BasePart") then
        table.insert(lines, "Position: " .. tostring(instance.Position))
        table.insert(lines, "Size: " .. tostring(instance.Size))
    elseif instance:IsA("ValueBase") then
        local okv, value = pcall(function() return instance.Value end)
        if okv then table.insert(lines, "Value: " .. tostring(value)) end
    elseif instance:IsA("RemoteEvent") or instance:IsA("RemoteFunction") or instance:IsA("UnreliableRemoteEvent") then
        table.insert(lines, "Remote: yes")
    end
    return table.concat(lines, "\n")
end

local function preview()
    local n = math.min(40, #scanResults)
    local head = {}
    for i = 1, n do
        head[i] = scanResults[i]
    end
    output.Text = table.concat(head, "\n\n") .. "\n\n-- Vorschau " .. n .. " / " .. #scanResults .. " --"
end

local function getScanRoots()
    local roots = {}
    for _, serviceName in ipairs(SERVICES) do
        local ok, service = pcall(function() return game:GetService(serviceName) end)
        if ok and service then table.insert(roots, service) end
    end
    if player.Character then table.insert(roots, player.Character) end
    return roots
end

local function scanGame()
    if scanning then return end
    scanning = true
    scannedCount = 0
    scanResults = {}
    scanButton.Text = "Stop"
    scanButton.BackgroundColor3 = Color3.fromRGB(100, 100, 110)
    progressFill.Size = UDim2.new(0, 0, 1, 0)
    status.Text = "Sammle Objekte..."

    local instances = {}
    local seen = {}
    for _, root in ipairs(getScanRoots()) do
        if not seen[root] then
            seen[root] = true
            table.insert(instances, root)
        end
        local ok, descendants = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, instance in ipairs(descendants) do
                if not seen[instance] then
                    seen[instance] = true
                    table.insert(instances, instance)
                end
            end
        end
    end

    local total = #instances
    table.insert(scanResults, "-- Game Scanner --\nObjekte: " .. total)
    preview()

    for index, instance in ipairs(instances) do
        if not scanning then break end
        local ok, description = pcall(describeInstance, instance)
        table.insert(scanResults, ok and description or "Fehler")
        scannedCount = index
        if index % BATCH_SIZE == 0 or index == total then
            status.Text = string.format("Fortschritt: %d / %d", index, total)
            progressFill.Size = UDim2.new(total > 0 and index / total or 0, 0, 1, 0)
            if index % (BATCH_SIZE * 4) == 0 or index == total then
                preview()
            end
            RunService.Heartbeat:Wait()
            task.wait(SCAN_DELAY)
        end
    end

    preview()
    status.Text = scanning and ("Fertig: " .. scannedCount) or ("Abbruch: " .. scannedCount)
    progressFill.Size = UDim2.new(1, 0, 1, 0)
    scanning = false
    scanButton.Text = "Scan starten"
    scanButton.BackgroundColor3 = Color3.fromRGB(50, 105, 190)
end

scanButton.MouseButton1Click:Connect(function()
    if scanning then
        scanning = false
        status.Text = "Abbruch..."
    else
        task.spawn(scanGame)
    end
end)

copyButton.MouseButton1Click:Connect(function()
    local text = table.concat(scanResults, "\n\n")
    if setclipboard then
        setclipboard(text)
        status.Text = "Kopiert: " .. #scanResults .. " Eintraege"
    else
        output.Text = text
        output:CaptureFocus()
        status.Text = "Kein setclipboard, Text im Feld"
    end
end)

clearButton.MouseButton1Click:Connect(function()
    if scanning then return end
    scanResults = {}
    scannedCount = 0
    output.Text = ""
    progressFill.Size = UDim2.new(0, 0, 1, 0)
    status.Text = "Geleert"
end)

closeButton.MouseButton1Click:Connect(function()
    scanning = false
    gui:Destroy()
end)