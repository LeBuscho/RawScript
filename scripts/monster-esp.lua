if not game:IsLoaded() then game.Loaded:Wait() end
repeat task.wait() until game.Players.LocalPlayer

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Window = Rayfield:CreateWindow({
    name = "Monster Hub",
    subtitle = "by CoolStudios",
    theme = "amethyst",
    sidebarLayout = true,
    configuration = {
        autoSave = true,
        autoLoad = true,
        fileName = "MonsterHub",
    },
})

local Main = Window:CreateTab({ name = "ESP" })
local Misc = Window:CreateTab({ name = "Misc" })

local Config = {
    espEnabled = false,
    showName = true,
    showDistance = true,
    showHealth = true,
    outline = true,
    fill = true,
    color = Color3.fromRGB(255, 0, 0),
}

local espObjects = {}
local running = true

local function getRoot()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function clearEsp()
    for obj, data in pairs(espObjects) do
        pcall(function() data.highlight:Destroy() end)
        pcall(function() data.billboard:Destroy() end)
        espObjects[obj] = nil
    end
end

local function createEsp(model)
    if espObjects[model] then return end
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if not root then return end

    local highlight = Instance.new("Highlight")
    highlight.FillTransparency = Config.fill and 0.6 or 1
    highlight.OutlineTransparency = Config.outline and 0 or 1
    highlight.FillColor = Config.color
    highlight.OutlineColor = Config.color
    highlight.Parent = model

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 150, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 4, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = root

    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1, 0, 1, 0)
    text.BackgroundTransparency = 1
    text.TextColor3 = Color3.new(1, 1, 1)
    text.TextStrokeTransparency = 0.3
    text.Font = Enum.Font.SourceSansBold
    text.TextSize = 14
    text.Text = ""
    text.Parent = billboard

    espObjects[model] = {highlight = highlight, billboard = billboard, text = text, root = root}
end

local function updateHighlightStyle()
    for _, data in pairs(espObjects) do
        if data.highlight then
            data.highlight.FillTransparency = Config.fill and 0.6 or 1
            data.highlight.OutlineTransparency = Config.outline and 0 or 1
            data.highlight.FillColor = Config.color
            data.highlight.OutlineColor = Config.color
        end
    end
end

Main:CreateToggle({
    name = "Monster ESP",
    flag = "MonsterESP",
    callback = function(v)
        Config.espEnabled = v
        if not v then clearEsp() end
    end,
})

Main:CreateToggle({
    name = "Outline",
    flag = "ShowOutline",
    value = true,
    callback = function(v)
        Config.outline = v
        updateHighlightStyle()
    end,
})

Main:CreateToggle({
    name = "Fill",
    flag = "ShowFill",
    value = true,
    callback = function(v)
        Config.fill = v
        updateHighlightStyle()
    end,
})

Main:CreateToggle({
    name = "Name",
    flag = "ShowName",
    value = true,
    callback = function(v) Config.showName = v end,
})

Main:CreateToggle({
    name = "Distance",
    flag = "ShowDist",
    value = true,
    callback = function(v) Config.showDistance = v end,
})

Main:CreateToggle({
    name = "Health",
    flag = "ShowHealth",
    value = true,
    callback = function(v) Config.showHealth = v end,
})

Main:CreateColorPicker({
    name = "Farbe",
    flag = "EspColor",
    value = Color3.fromRGB(255, 0, 0),
    callback = function(v)
        Config.color = v
        updateHighlightStyle()
    end,
})

Misc:CreateButton({
    name = "Unload",
    callback = function()
        running = false
        clearEsp()
        Window:Unload()
    end,
})

RunService.RenderStepped:Connect(function()
    if not running or not Config.espEnabled then return end

    local monster = workspace:FindFirstChild("Monster")
    if not monster then
        clearEsp()
        return
    end

    local root = getRoot()
    local hum = monster:FindFirstChildOfClass("Humanoid")
    local mRoot = monster:FindFirstChild("HumanoidRootPart") or monster.PrimaryPart or monster:FindFirstChildWhichIsA("BasePart")

    if not mRoot then return end

    if not espObjects[monster] then
        createEsp(monster)
    end

    local data = espObjects[monster]
    if data and data.text then
        local lines = {}
        if Config.showName then table.insert(lines, "Monster") end
        if Config.showHealth and hum then
            table.insert(lines, "HP: " .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth))
        end
        if Config.showDistance and root then
            local dist = math.floor((mRoot.Position - root.Position).Magnitude)
            table.insert(lines, dist .. "m")
        end
        data.text.Text = table.concat(lines, "\n")
    end
end)

Window:Notify({ title = "Monster Hub", content = "geladen", duration = 3 })