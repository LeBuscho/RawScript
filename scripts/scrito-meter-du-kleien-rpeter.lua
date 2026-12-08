local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Parent = script.Parent
local Shared = ReplicatedStorage:WaitForChild("Shared")
local v1 = require(Shared.Config)
local v2 = require(Shared.Look)
local Remotes = Shared:WaitForChild("Remotes")
local v3 = require(Remotes)
v2.apply()
local MapPreview = workspace:FindFirstChild("MapPreview")
if MapPreview then
    MapPreview:Destroy()
end

local function loading(a0, a1) --[[ Upvalues: Players (copy) ]]
    Players.LocalPlayer:SetAttribute("LoadStatus", a0)
    Players.LocalPlayer:SetAttribute("LoadProgress", a1)
end

Players.LocalPlayer:SetAttribute("LoadStatus", "Connecting...")
Players.LocalPlayer:SetAttribute("LoadProgress", 0.05)
local v4 = v3.wait()
v3 = require(Parent.Core.EarlyEvents)
v3.hold(v4.Anim, 1)
v3.hold(v4.Combat, 2)
Players.LocalPlayer:SetAttribute("LoadStatus", "Building the world...")
Players.LocalPlayer:SetAttribute("LoadProgress", 0.2)
local Assets = ReplicatedStorage:WaitForChild("Assets")
Assets:WaitForChild("Meshes")
task.spawn(function() --[[ Upvalues: Players (copy) ]]
    local PlayerScripts = Players.LocalPlayer:WaitForChild("PlayerScripts", 10)
    local v6 = PlayerScripts and PlayerScripts:WaitForChild("PlayerModule", 5)
    if v6 then
        local v7, v8 = pcall(require, v6)
        if v7 then
            if type(v8) == "table" and v8.GetControls then
                v8:GetControls():Disable()
            end
        end
    end

end)
local Health = Enum.CoreGuiType.Health
local v9 = {Enum.CoreGuiType.Backpack, Health, Enum.CoreGuiType.PlayerList}
local v10 = nil
local v11 = nil
for k1, k2 in v9 do
    pcall(StarterGui.SetCoreGuiEnabled, StarterGui, k2, false)
end

local BindableEvent = Instance.new("BindableEvent")
BindableEvent.Event:Connect(function() --[[ Upvalues: v4 (copy) ]]
    v4.Combat:FireServer("reset")
end)
task.spawn(function() --[[ Upvalues: StarterGui (copy), BindableEvent (copy) ]]
    for i1 = 1, 40 do
        if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", BindableEvent) then
            return
        end

        task.wait(0.25)
    end

end)
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local v14 = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
if v14 then
    v14.KeyboardKeyCode = Enum.KeyCode.T
    UserInputService.InputBegan:Connect(function(a0, a1) --[[ Upvalues: UserInputService (copy), v14 (copy) ]]
        if a0.KeyCode == Enum.KeyCode.Return and not a1 and not UserInputService:GetFocusedTextBox() then
            v14.KeyboardKeyCode = Enum.KeyCode.Return
        end

    end)
    UserInputService.InputEnded:Connect(function(a0) --[[ Upvalues: v14 (copy) ]]
        if a0.KeyCode == Enum.KeyCode.Return then
            v14.KeyboardKeyCode = Enum.KeyCode.T
        end

    end)
end

local TextChatService1 = game:GetService("TextChatService")
local v15 = {"FFADAD", "FFD6A5", "FDFFB6", "CAFFBF", "9BF6FF", "A0C4FF", "BDB2FF"}
local v16 = {}
for i2 = 1, 7 do
    local v20 = v15[(i2 - 1) % #v15 + 1]
    local v21 = ("[Owner]"):sub(i2, i2)
    local v22 = ("<font color=\"#%s\">%s</font>"):format(v20, v21)
    table.insert(v16, v22)
end

local v23 = table.concat(v16)
v16 = "<b>" .. v23 .. "</b> "
TextChatService1.OnIncomingMessage = function(a0) --[[ Upvalues: Players (copy), v16 (ref) ]]
    local TextSource = a0.TextSource
    local v26 = TextSource and Players:GetPlayerByUserId(TextSource.UserId)
    if v26 and v26:GetAttribute("ChatOwner") == true then
        TextSource = Instance.new("TextChatMessageProperties")
        TextSource.PrefixText = v16 .. a0.PrefixText
        return TextSource
    end

    return nil
end

local v27 = require(Parent.Core.Input)
local v28 = require(Parent.Core.Settings)
local v29 = require(Parent.Core.Sounds)
local v30 = require(Parent.World.WorldClient)
local v31 = require(Parent.World.Particles)
local v32 = require(Parent.World.Clouds)
local v33 = require(Parent.World.FluidVision)
local v34 = require(Parent.World.LeafWind)
local v35 = require(Parent.Character.Movement)
local v36 = require(Parent.Character.CameraController)
local v37 = require(Parent.Character.CharacterAnimator)
v37.playSound = v29.play
local v38 = require(Shared.Blocks)

local function quiet(a0) --[[ Upvalues: v38 (copy) ]]
    local v39 = true
    if v38.FLUID[a0] == nil then
        v39 = a0 == v38.FIRE
    end

    return v39
end

v30.onChange(function(a0, a1, a2, a3, a4) --[[ Upvalues: v30 (copy), v38 (copy), v29 (copy) ]]
    if v30.quiet then
        return
    end

    if a3 ~= 0 then
        if a4 == 0 then
            local v40 = true
            if v38.FLUID[a3] == nil then
                v40 = a3 == v38.FIRE
            end

            if not v40 then
                v29.block("dig", a3, a0 + 0.5, a1 + 0.5, a2 + 0.5)
                return
                -- branch continues at 62
            end
        end
    end

    if a4 ~= 0 then
        local v41 = true
        if v38.FLUID[a4] == nil then
            v41 = a4 == v38.FIRE
        end

        if not v41 then
            v29.block("place", a4, a0 + 0.5, a1 + 0.5, a2 + 0.5)
        end
    end

end)
local v42 = require(Parent.Character.Viewmodel)
local v43 = require(Parent.Combat.Interaction)
local v44 = require(Parent.Combat.CombatClient)
local v45 = require(Parent.Combat.ArrowClient)
local v46 = require(Parent.Combat.CrystalClient)
local v47 = require(Parent.UI.Ui)
local v48 = require(Parent.UI.Hud)
local v49 = require(Parent.UI.Menus)
local v50 = require(Parent.UI.CreativeMenu)
local v51 = require(Parent.UI.TouchControls)
local v52 = require(Parent.UI.Topbar)
v30.init(v4)
v27.init()
v28.init(v27, v4.Prefs)
v47.init()
v35.init(v30.isSolid, v30.get)
v31.init(v30.isSolid, v30.get)
v36.init(v35, v30.isSolid, v27)

local function blockedByOthers(a0, a1, a2) --[[ Upvalues: v37 (copy) ]]
    local v53 = v37.blockedByOthers(a0, a1, a2)
    return v53
end

local v54 = {
    WorldClient = v30,
    Movement = v35,
    Input = v27,
    Particles = v31,
    remotes = v4,
    Animator = v37,
    Crystals = v46,
    blockedByOthers = blockedByOthers
}
v43.init(v54)
v54 = {Particles = v31, Sounds = v29, WorldClient = v30}
v46.init(v54)
v47 = {
    Movement = v35,
    Interaction = v43,
    CameraController = v36,
    remotes = v4,
    WorldClient = v30,
    Particles = v31,
    Settings = v28,
    Input = v27,
    Animator = v37,
    Sounds = v29,
    Crystals = v46
}
v37.init(v47)
require(Parent.World.TrialClient).init(v47)
v42.init(v47)
v48.init(v47)
v47.Hud = v48
require(Parent.UI.Scoreboard).init()
require(Parent.UI.SeasonTrack).init()
require(Parent.UI.FrozenScreen).init()
require(Parent.UI.TabList).init()
v49.init(v47)
v47.Menus = v49
v50.init(v47)
v47.CreativeMenu = v50
local v55 = require(Parent.UI.Inventory)
v55.init(v47)
v47.Inventory = v55
local v56 = require(Parent.UI.Shop)
v56.init(v47)
v47.Shop = v56
local v57 = require(Shared.Items)

local function maceMode() --[[ Upvalues: v57 (copy), Players (copy), v48 (copy) ]]
    v57.maceMode = Players.LocalPlayer:GetAttribute("MaceMode") or "density"
    v48.refreshIcons()
end

local v58 = Players.LocalPlayer:GetAttributeChangedSignal("MaceMode")
v58:Connect(maceMode)
v57.maceMode = Players.LocalPlayer:GetAttribute("MaceMode") or "density"
v48.refreshIcons()
local v59 = require(Parent.UI.Classes)
v59.init(v47)
v47.Classes = v59
local v60 = require(Parent.UI.PrestigeMenu)
v60.init(v47)
v47.PrestigeMenu = v60
local v61 = require(Parent.UI.ItemsMenu)
v61.init(v47)
v47.ItemsMenu = v61
local v62 = require(Parent.UI.UpgradesMenu)
v62.init(v47)
v47.UpgradesMenu = v62
local v63 = require(Parent.UI.QuestsMenu)
v63.init(v47)
v47.QuestsMenu = v63
local v64 = require(Parent.UI.GroupRewardMenu)
v64.init(v47)
v47.GroupRewardMenu = v64
local v66, v67 = pcall(function() --[[ Upvalues: Parent (copy), v47 (copy) ]]
    local v65 = require(Parent.UI.Offers)
    v65.init(v47)
    v47.Offers = v65
end)
if not v66 then
    warn("[Offers] " .. tostring(v67))
end

local v68 = require(Shared.Hub)
local ANGEL_STAND = v68.ANGEL_STAND
local v69 = ANGEL_STAND.X + 0.5
local v70 = v68.Y + 3
local v71 = {name = "StarterBundlePrompt", action = "Open", object = "God Bundle"}
local v72 = Vector3.new(v69, v70, ANGEL_STAND.Y + 0.5)
v71.at = v72 * v1.BLOCK
v71.color = Color3.fromRGB(90, 230, 90)
v71.distance = 3.25 * v1.BLOCK

local function onTrigger() --[[ Upvalues: v56 (copy), v27 (copy), v49 (copy) ]]
    if v56.isOpen() or v27.menuOpen() then
        return
    end

    v49.closeAll()
    v56.open()
end

v71.onTrigger = onTrigger
local v73 = require(Parent.UI.HubPrompt).new(v71)
game:GetService("RunService").Heartbeat:Connect(function() --[[ Upvalues: v73 (copy), v56 (copy), v27 (copy) ]]
    local v74 = v73
    local v77 = not v56.isOpen() and not v27.menuOpen()
    v74.Enabled = v77
end)
local v78 = require(Shared.Hub)
local FIREWORK_STAND = v78.FIREWORK_STAND
local v79 = FIREWORK_STAND.X + 0.5
local v80 = v78.Y + 3
local v81 = {name = "FireworkClassPrompt", action = "Open", object = "Firework Class"}
local v82 = Vector3.new(v79, v80, FIREWORK_STAND.Y + 0.5)
v81.at = v82 * v1.BLOCK
v81.color = Color3.fromRGB(255, 96, 96)
v81.distance = 3.25 * v1.BLOCK

local function onTrigger1() --[[ Upvalues: v59 (copy), v27 (copy), v49 (copy) ]]
    if v59.isOpen() or v27.menuOpen() then
        return
    end

    v49.closeAll()
    v59.open("firework")
end

v81.onTrigger = onTrigger1
local v83 = require(Parent.UI.HubPrompt).new(v81)
game:GetService("RunService").Heartbeat:Connect(function() --[[ Upvalues: v83 (copy), v59 (copy), v27 (copy) ]]
    local v84 = v83
    local v87 = not v59.isOpen() and not v27.menuOpen()
    v84.Enabled = v87
end)
v51.init(v47)
require(Parent.UI.GamepadNav).init(v47)
v51 = require(Parent.UI.Coins)
v51.init(v47)
v47.Coins = v51
v51 = require(Parent.World.HubHide)
local v88 = {WorldClient = v30, Animator = v37, Movement = v35}
v51.init(v88)
v47.HubHide = v51
v44.init(v47)
v45.init(v47)
require(Parent.World.Snowmen).init(v47)
v43.onShoot = v45.predict
v43.onPearl = v45.predictPearl
v43.onPotion = v45.predictPotion
v51 = require(Parent.UI.AdminPlayers)
v51.init(v47)
v47.AdminPlayers = v51
v51 = require(Parent.UI.GiftsMenu)
v51.init(v47)
v47.GiftsMenu = v51
v51 = require(Parent.UI.SeasonPassMenu)
v51.init(v47)
v47.SeasonPassMenu = v51
v52.init(v47)
v52 = require(Parent.UI.Cosmetics)
v52.init(v47)
v47.Cosmetics = v52
local v89 = "UpgradesMenu"
v52 = {
    "Shop",
    "Classes",
    "PrestigeMenu",
    "ItemsMenu",
    v89,
    "QuestsMenu",
    "GroupRewardMenu",
    "Inventory",
    "CreativeMenu",
    "Cosmetics",
    "AdminPlayers",
    "GiftsMenu",
    "SeasonPassMenu"
}

local function closeOthers(a0) --[[ Upvalues: v52 (copy), v47 (copy), v49 (copy) ]]
    local v90 = v52
    local v91 = nil
    local v92 = nil
    for k3, k4 in v90 do
        local v93 = v47[k4]
        if v93 and v93 ~= a0 and v93.isOpen and v93.close and v93.isOpen() then
            pcall(v93.close)
        end
    end

    if v49.anyOpen() then
        v49.closeAll()
    end
end

local v94 = v52
local v95 = nil
local v96 = nil
for k5, k6 in v94 do
    v44 = v47[k6]
    if v44 then
        local v97 = "openEditor"
        local v98 = {"open", v97}
        local v99 = nil
        local v100 = nil
        for k7, k8 in v98 do
            local v101 = v44[k8]
            if type(v101) == "function" then
                v44[k8] = function(...) --[[ Upvalues: closeOthers (copy), v44 (copy), v101 (copy) ]]
                    closeOthers(v44)
                    local v102 = v101(...)
                    return v102
                end
            end
        end

        v98 = v44.toggle
        if type(v98) == "function" and v44.isOpen then
            v44.toggle = function(...) --[[ Upvalues: v44 (copy), closeOthers (copy), v98 (copy) ]]
                if not v44.isOpen() then
                    closeOthers(v44)
                end

                local v103 = v98(...)
                return v103
            end
        end
    end
end

task.spawn(function() --[[ Upvalues: Parent (copy), v47 (copy) ]]
    local v104, v105 = pcall(require(Parent.World.ChestsClient).init, v47)
    if not v104 then
        warn("[Chests] " .. tostring(v105))
    end

end)
v32.setVisible(v1.Look.clouds)
v33.init(v30.get)
v34.init(v30)
task.spawn(function() --[[ Upvalues: Parent (copy), v35 (copy), v27 (copy) ]]
    local v106, v107 = pcall(require(Parent.World.HubProps).build)
    if not v106 then
        warn("[Hub] props: " .. tostring(v107))
    end

    local v108, v109 = pcall(require(Parent.World.JumpGuide).init, v35)
    if not v108 then
        warn("[Hub] jump guide: " .. tostring(v109))
    end

    local v110, v111 = pcall(require(Parent.World.StatsBoard).init)
    if not v110 then
        warn("[Hub] stats board: " .. tostring(v111))
    end

    local v112 = {Input = v27}
    local v113, v114 = pcall(require(Parent.World.EventBoard).init, v112)
    if not v113 then
        warn("[Hub] event board: " .. tostring(v114))
    end

end)
table.insert(v28.listeners, function() --[[ Upvalues: v32 (copy), v1 (copy) ]]
    v32.setVisible(v1.Look.clouds)
end)

local function onBuild() --[[ Upvalues: Players (copy), v35 (copy), v43 (copy) ]]
    local v115 = Players.LocalPlayer:GetAttribute("Build") == true
    v35.creative = v115
    v43.setCreative(v115)
end

local v116 = Players.LocalPlayer:GetAttributeChangedSignal("Build")
v116:Connect(onBuild)
local v117 = Players.LocalPlayer:GetAttribute("Build") == true
v35.creative = v117
v43.setCreative(v117)
v30.onChange(function(a0, a1, a2, a3, a4) --[[ Upvalues: v38 (copy), v30 (copy), v31 (copy) ]]
    if a3 ~= 0 then
        if a4 == 0 then
            local v118 = true
            if v38.FLUID[a3] == nil then
                v118 = a3 == v38.FIRE
            end

            if not v118 and not v30.quiet then
                v31.burst(a0, a1, a2, a3)
            end
        end
    end

end)
onBuild = {}
local FLUID = require(Shared.Blocks).FLUID
v30.onChange(function(a0, a1, a2, a3, a4) --[[ Upvalues: onBuild (copy), FLUID (copy) ]]
    local v119 = a0 .. "," .. a1 .. "," .. a2
    local v120 = onBuild
    if FLUID[a4] == "lava" then
        local v121 = {a0, a1, a2}
        if v121 then
            -- jump to 20
        end
    end

    local v122 = nil
    v120[v119] = v122
end)

local function animAxis(a0, a1)
    a0 = math.abs(a0)
    return a0 < a1 and (a1 - a0) / (a1 * a1) or 0
end

local function lavaTick(a0) --[[ Upvalues: onBuild (copy), v30 (copy), v31 (copy) ]]
    local v125 = math.floor(a0.x)
    local v126 = math.floor(a0.y)
    local v127 = math.floor(a0.z)
    local v128 = onBuild
    local v129 = nil
    local v130 = nil
    for k9, k10 in v128 do
        local v131 = k10[1]
        local v132 = k10[2]
        local v133 = k10[3]
        local v134 = v131 - v125
        local v135 = v132 - v126
        local v136 = v133 - v127
        local v137 = math.abs(v134)
        local v140 = math.abs(v135)
        local v142 = (v137 < 16 and (16 - v137) / 256 or 0) * (v140 < 16 and (16 - v140) / 256 or 0)
        local v143 = math.abs(v136)
        local v146 = v142 * (v143 < 16 and (16 - v143) / 256 or 0)
        local v147 = math.abs(v134)
        local v149 = math.abs(v135)
        local v151 = (v147 < 32 and (32 - v147) / 1024 or 0) * (v149 < 32 and (32 - v149) / 1024 or 0)
        local v152 = math.abs(v136)
        local v155 = 667 * (v146 + v151 * (v152 < 32 and (32 - v152) / 1024 or 0))
        if 0 < v155 and math.random() < v155 / 100 and v30.get(v131, v132 + 1, v133) == 0 then
            local v156 = v131 + math.random()
            v31.lava(v156, v132 + 1, v133 + math.random())
        end
    end
end

v27.on("slot", v43.select)
v27.on("slotDelta", function(a0) --[[ Upvalues: v43 (copy) ]]
    v43.select(v43.selected + a0)
end)
v27.on("swap", v43.swapHands)
v27.on("perspective", v36.cycle)
v27.on("debug", v48.toggleDebug)
v27.on("skin", function() --[[ Upvalues: Players (copy), v4 (copy) ]]
    local Character = Players.LocalPlayer.Character
    local v157
    if Character and Character:GetAttribute("SkinMode") == "avatar" then
        v157 = "pixel"
    else
        v157 = "avatar"
    end

    v4.SetSkin:FireServer(v157)
end)
while not v30.loaded do
    task.wait()
end

v30.buildBudget = 0.02
local v158 = false
Players.LocalPlayer:SetAttribute("LoadStatus", "Loading textures...")
Players.LocalPlayer:SetAttribute("LoadProgress", 0.45)
local v159 = require(Shared.Blocks)
local v160 = require(Shared.Items)
local v161 = require(Shared.Rig)
local v162 = require(Shared.BlockData)
local v163 = {}
local v164 = {}

local function add(a0) --[[ Upvalues: v163 (copy), v164 (ref) ]]
    if type(a0) == "string" and a0 ~= "" and not v163[a0] then
        v163[a0] = true
        table.insert(v164, a0)
    end
end

local defs = v159.defs
local v165 = nil
local v166 = nil
for k11, k12 in defs do
    local tex = k12.tex
    if type(tex) == "string" and tex ~= "" and not v163[tex] then
        v163[tex] = true
        table.insert(v164, tex)
    end

    tex = k12.iconTex
    if type(tex) == "string" and tex ~= "" and not v163[tex] then
        v163[tex] = true
        table.insert(v164, tex)
    end
end

defs = v159.CrackPages
v165 = nil
v166 = nil
for k13, k14 in defs do
    if type(k14) == "string" and k14 ~= "" and not v163[k14] then
        v163[k14] = true
        table.insert(v164, k14)
    end
end

defs = v160.ICONS
if type(defs) == "string" and defs ~= "" and not v163[defs] then
    v163[defs] = true
    table.insert(v164, defs)
end

defs = v160.ICONS_PACK
if type(defs) == "string" and defs ~= "" and not v163[defs] then
    v163[defs] = true
    table.insert(v164, defs)
end

defs = v160.ICONS_WEAPONS
if type(defs) == "string" and defs ~= "" and not v163[defs] then
    v163[defs] = true
    table.insert(v164, defs)
end

defs = v37.ARMOR_BOX_IMAGES
local v167 = nil
local v168 = nil
for k15, k16 in defs do
    if type(k16) == "string" and k16 ~= "" and not v163[k16] then
        v163[k16] = true
        table.insert(v164, k16)
    end
end

defs = v37.FIRE_GRID
v167 = nil
v168 = nil
for k17, k18 in defs do
    if type(k18) == "string" and k18 ~= "" and not v163[k18] then
        v163[k18] = true
        table.insert(v164, k18)
    end
end

defs = v159.EXTRA_ICONS
if type(defs) == "string" and defs ~= "" and not v163[defs] then
    v163[defs] = true
    table.insert(v164, defs)
end

defs = v159.PACK_ICONS
if type(defs) == "string" and defs ~= "" and not v163[defs] then
    v163[defs] = true
    table.insert(v164, defs)
end

defs = {}
local v169 = v164
v164 = defs
local Cosmetics = Shared.Cosmetics
local list = require(Cosmetics).list
k17 = nil
k18 = nil
for k19, k20 in list do
    local v170 = "imageM"
    local v171 = {"image", v170, "front", "back", "skin", "icon"}
    local v172 = nil
    local v173 = nil
    for k21, k22 in v171 do
        local v174 = k20[k22]
        if type(v174) == "string" and v174 ~= "" and not v163[v174] then
            v163[v174] = true
            table.insert(v164, v174)
        end
    end

    local v175 = k20.frames and k20.frames.image
    if type(v175) == "string" and v175 ~= "" and not v163[v175] then
        v163[v175] = true
        table.insert(v164, v175)
    end
end

local WingRig = Parent.Character.WingRig
local TEXTURES = require(WingRig).TEXTURES
k17 = nil
k18 = nil
for k23, k24 in TEXTURES do
    if type(k24) == "string" and k24 ~= "" and not v163[k24] then
        v163[k24] = true
        table.insert(v164, k24)
    end
end

local CosmeticFx = Parent.Character.CosmeticFx
local TEXTURES1 = require(CosmeticFx).TEXTURES
k17 = nil
k18 = nil
for k25, k26 in TEXTURES1 do
    if type(k26) == "string" and k26 ~= "" and not v163[k26] then
        v163[k26] = true
        table.insert(v164, k26)
    end
end

v164 = v169
v169 = v159.PACK3_ICONS
if type(v169) == "string" and v169 ~= "" and not v163[v169] then
    v163[v169] = true
    table.insert(v164, v169)
end

v169 = v159.PACK_ICONS2
if type(v169) == "string" and v169 ~= "" and not v163[v169] then
    v163[v169] = true
    table.insert(v164, v169)
end

v169 = v159.ITEM_ICONS
if type(v169) == "string" and v169 ~= "" and not v163[v169] then
    v163[v169] = true
    table.insert(v164, v169)
end

local v176 = require(Shared.Items)
local ICONS4 = v176.ICONS4
if type(ICONS4) == "string" and ICONS4 ~= "" and not v163[ICONS4] then
    v163[ICONS4] = true
    k25 = ICONS4
    table.insert(v164, k25)
end

ICONS4 = v176.ICONS_PACK
if type(ICONS4) == "string" and ICONS4 ~= "" and not v163[ICONS4] then
    v163[ICONS4] = true
    k25 = ICONS4
    table.insert(v164, k25)
end

ICONS4 = v176.ICONS_WEAPONS
if type(ICONS4) == "string" and ICONS4 ~= "" and not v163[ICONS4] then
    v163[ICONS4] = true
    k25 = ICONS4
    table.insert(v164, k25)
end

if type(v159.ITEM_SPRITES) == "table" then
    local ITEM_SPRITES = v159.ITEM_SPRITES
    local v177 = nil
    local v178 = nil
    for k27, k28 in ITEM_SPRITES do
        if type(k28) == "string" and k28 ~= "" and not v163[k28] then
            v163[k28] = true
            table.insert(v164, k28)
        end
    end
else
    local ITEM_SPRITES1 = v159.ITEM_SPRITES
    if type(ITEM_SPRITES1) == "string" and ITEM_SPRITES1 ~= "" and not v163[ITEM_SPRITES1] then
        v163[ITEM_SPRITES1] = true
        table.insert(v164, ITEM_SPRITES1)
    end
end

local FONT = require(Parent.UI.McGui).FONT
if type(FONT) == "string" and FONT ~= "" and not v163[FONT] then
    v163[FONT] = true
    table.insert(v164, FONT)
end

local IMAGE = require(Parent.UI.McGui).IMAGE
if type(IMAGE) == "string" and IMAGE ~= "" and not v163[IMAGE] then
    v163[IMAGE] = true
    table.insert(v164, IMAGE)
end

local SHIELD_IMAGE = require(Parent.World.ItemTextures).SHIELD_IMAGE
if type(SHIELD_IMAGE) == "string" and SHIELD_IMAGE ~= "" and not v163[SHIELD_IMAGE] then
    v163[SHIELD_IMAGE] = true
    table.insert(v164, SHIELD_IMAGE)
end

local world = v160.ATLAS.world
if type(world) == "string" and world ~= "" and not v163[world] then
    v163[world] = true
    table.insert(v164, world)
end

local icon = v160.ATLAS.icon
if type(icon) == "string" and icon ~= "" and not v163[icon] then
    v163[icon] = true
    table.insert(v164, icon)
end

local world1 = v160.ATLAS_ORIGINAL.world
if type(world1) == "string" and world1 ~= "" and not v163[world1] then
    v163[world1] = true
    table.insert(v164, world1)
end

local icon1 = v160.ATLAS_ORIGINAL.icon
if type(icon1) == "string" and icon1 ~= "" and not v163[icon1] then
    v163[icon1] = true
    table.insert(v164, icon1)
end

icon1 = v161.SkinTextures
local v179 = nil
local v180 = nil
for k29, k30 in icon1 do
    if type(k30) == "string" and k30 ~= "" and not v163[k30] then
        v163[k30] = true
        table.insert(v164, k30)
    end
end

icon1 = v161.SkinIconTextures
v179 = nil
v180 = nil
for k31, k32 in icon1 do
    if type(k32) == "string" and k32 ~= "" and not v163[k32] then
        v163[k32] = true
        table.insert(v164, k32)
    end
end

icon1 = v162.armorImages
if not icon1 then
    icon1 = {}
end

v179 = nil
v180 = nil
for k33, k34 in icon1 do
    k26 = "rbxassetid://" .. k34
    if type(k26) == "string" and k26 ~= "" and not v163[k26] then
        v163[k26] = true
        table.insert(v164, k26)
    end
end

icon1 = v2.IMAGES
v179 = nil
v180 = nil
for k35, k36 in icon1 do
    if type(k36) == "string" and k36 ~= "" and not v163[k36] then
        v163[k36] = true
        table.insert(v164, k36)
    end
end

local GearFx = Parent.Character.GearFx
local TEXTURES2 = require(GearFx).TEXTURES
v179 = nil
v180 = nil
for k37, k38 in TEXTURES2 do
    if type(k38) == "string" and k38 ~= "" and not v163[k38] then
        v163[k38] = true
        table.insert(v164, k38)
    end
end

TEXTURES2 = v31.IMAGE
if type(TEXTURES2) == "string" and TEXTURES2 ~= "" and not v163[TEXTURES2] then
    v163[TEXTURES2] = true
    table.insert(v164, TEXTURES2)
end

if v162.crystal and v162.crystal.texture then
    local v181 = "rbxassetid://" .. v162.crystal.texture
    if type(v181) == "string" and v181 ~= "" and not v163[v181] then
        v163[v181] = true
        table.insert(v164, v181)
    end
end

add = ReplicatedStorage.Assets.Meshes:GetChildren()
v162 = #v164 + #add
local v182 = 0

local function progress() --[[ Upvalues: v182 (ref), v162 (copy), Players (copy) ]]
    v182 = v182 + 1
    local v183 = v182 / math.max(v162, 1)
    local v184 = math.min(v183, 1) * 0.53 + 0.45
    Players.LocalPlayer:SetAttribute("LoadStatus", "Loading textures...")
    Players.LocalPlayer:SetAttribute("LoadProgress", v184)
end

local ContentProvider = game:GetService("ContentProvider")
local v185 = {}
local ICONS_PACK = v160.ICONS_PACK
local v186 = {
    v160.ICONS_WEAPONS,
    ICONS_PACK,
    v160.ICONS,
    v160.ICONS4,
    v159.ITEM_ICONS,
    v159.PACK_ICONS,
    v159.EXTRA_ICONS,
    require(Parent.UI.McGui).FONT,
    require(Parent.UI.McGui).IMAGE
}
k26 = nil
local v187 = nil
for k39, k40 in v186 do
    if type(k40) == "string" and k40 ~= "" then
        table.insert(v185, k40)
    end
end

v159 = table.clone(v185)
local icon2 = v160.ATLAS.icon
local v188 = {
    v160.ATLAS.world,
    icon2,
    v160.ATLAS_ORIGINAL.world,
    v160.ATLAS_ORIGINAL.icon,
    require(Parent.World.ItemTextures).SHIELD_IMAGE
}
local v189 = nil
v187 = nil
for k41, k42 in v188 do
    if type(k42) == "string" and k42 ~= "" then
        table.insert(v159, k42)
    end
end

v188 = v161.SkinTextures
v189 = nil
v187 = nil
for k43, k44 in v188 do
    if type(k44) == "string" and k44 ~= "" then
        table.insert(v159, k44)
    end
end

v188 = add
v189 = nil
v187 = nil
for k45, k46 in v188 do
    v185 = k46.Name
    if v185:sub(1, 8) == "BG_Item_" or v185:sub(1, 7) == "BG_Skin" or v185:sub(1, 10) == "BG_Block_S" then
        table.insert(v159, k46)
    end
end

local v190 = #v159
local v191 = 0
task.spawn(function() --[[ Upvalues: ContentProvider (copy), v159 (copy), v191 (ref), defs (copy), v158 (ref), v164 (ref), progress (copy), add (copy) ]]
    pcall(ContentProvider.PreloadAsync, ContentProvider, v159, function() --[[ Upvalues: v191 (upvalue) ]]
        v191 = v191 + 1
    end)
    pcall(ContentProvider.PreloadAsync, ContentProvider, defs)
    v158 = true
    pcall(ContentProvider.PreloadAsync, ContentProvider, v164, progress)
    pcall(ContentProvider.PreloadAsync, ContentProvider, add, progress)
end)
task.spawn(function() --[[ Upvalues: Parent (copy) ]]
    local v192, v193 = pcall(require(Parent.World.Warmup).keepAlive)
    if not v192 then
        warn("[CosmeticCache] " .. tostring(v193))
    end

end)
while not v30.ready do
    Players.LocalPlayer:SetAttribute("LoadStatus", "Building the world...")
    Players.LocalPlayer:SetAttribute("LoadProgress", 0.98)
    task.wait()
end

local function skipped() --[[ Upvalues: Players (copy) ]]
    return Players.LocalPlayer:GetAttribute("LoadSkip") == true
end

local v194 = os.clock()
while not v158 do
    if os.clock() - v194 >= 12 then
        break
    end

    if Players.LocalPlayer:GetAttribute("LoadSkip") == true then
        break
    end

    Players.LocalPlayer:SetAttribute("LoadStatus", "Loading first person...")
    Players.LocalPlayer:SetAttribute("LoadProgress", 0.98)
    task.wait()
end

v161 = false
task.spawn(function() --[[ Upvalues: Parent (copy), v161 (ref), Players (copy) ]]
    local v196, v197 = pcall(require(Parent.World.Warmup).run, function(a0) --[[ Upvalues: v161 (upvalue), Players (upvalue) ]]
        if not v161 then
            local v195 = 0.98 + 0.02 * a0
            Players.LocalPlayer:SetAttribute("LoadStatus", "Getting everything ready...")
            Players.LocalPlayer:SetAttribute("LoadProgress", v195)
        end

    end)
    if not v196 then
        warn("[Warmup] " .. tostring(v197))
    end

    v161 = true
end)
local v198 = os.clock()
while not v161 do
    if os.clock() - v198 >= 6 then
        break
    end

    if Players.LocalPlayer:GetAttribute("LoadSkip") == true then
        break
    end

    task.wait()
end

local v199
if v30.buildDone then
    v199 = 0.008
else
    v199 = 0.012
end

v30.buildBudget = v199
Players.LocalPlayer:SetAttribute("LoadStatus", "Ready")
Players.LocalPlayer:SetAttribute("LoadProgress", 1)
Players.LocalPlayer:SetAttribute("ClientReady", true)
local v201 = Players.LocalPlayer:GetAttribute("SpawnAt") or ReplicatedStorage:GetAttribute("Spawn") or v1.World.spawn
v35.teleport(v201.X, v201.Y, v201.Z)
v35.state.pitch = v36.SPAWN_PITCH
Shared = v1.Physics
ReplicatedStorage = buffer.create(22)
local v202 = 0
local wrap = v37.wrap

local function sendState() --[[ Upvalues: v35 (copy), v202 (ref), v43 (copy), ReplicatedStorage (copy), wrap (copy), v38 (copy), v4 (copy) ]]
    local state = v35.state
    local v203 = v202 + 1
    v202 = math.max(v203, v43.clock)
    buffer.writeu32(ReplicatedStorage, 18, v202)
    buffer.writef32(ReplicatedStorage, 0, state.x)
    buffer.writef32(ReplicatedStorage, 4, state.y)
    buffer.writef32(ReplicatedStorage, 8, state.z)
    buffer.writei16(ReplicatedStorage, 12, math.round(wrap(state.yaw) * 10000))
    buffer.writei16(ReplicatedStorage, 14, math.round(state.pitch * 10000))
    local v204
    if state.crouching then
        v204 = 1
    else
        v204 = 0
    end

    local v205
    if state.sprinting then
        v205 = 2
    else
        v205 = 0
    end

    local v206 = v204 + v205
    if state.onGround then
        v204 = 4
    else
        v204 = 0
    end

    local v207 = v206 + v204
    if state.usingItem then
        v206 = 16
    else
        v206 = 0
    end

    local v208 = v207 + v206
    buffer.writeu8(ReplicatedStorage, 16, v208)
    buffer.writeu8(ReplicatedStorage, 17, v38.byteId(v43.equip.item or 0) or 0)
    v4.Look:FireServer(ReplicatedStorage)
end

local function poseEye(a0, a1, a2) --[[ Upvalues: v35 (copy), Shared (copy) ]]
    local v209
    if not (v35.state.crouching and Shared.sneakEyeHeight) then
        v209 = Shared.eyeHeight
    end

    local v210 = a1 + v209
    return Vector3.new(a0, v210, a2)
end

local function lookVector() --[[ Upvalues: v35 (copy) ]]
    local state1 = v35.state
    return CFrame.fromEulerAnglesYXZ(state1.pitch, state1.yaw, 0).LookVector
end

v198 = 0
v164 = false
add = false

local function sprintInput() --[[ Upvalues: v27 (copy), add (ref), v36 (copy), v164 (ref), v28 (copy) ]]
    local v211 = v27.isDown("sprint")
    local v214 = v211 and not add
    add = v211
    if v36.lobbyView then
        v164 = false
        return true
    end

    if v28.values.autoSprint then
        return true
    end

    if not v28.values.toggleSprint then
        v164 = false
        return v211
    end

    if v214 then
        v164 = not v164
    end

    return v164
end

v182 = {frames = 0, ms = {}, since = os.clock()}
local clock = os.clock

local function timed(a0, a1) --[[ Upvalues: clock (copy), v182 (copy) ]]
    local v215 = clock()
    local v216 = v182.ms[a0] or 0
    v182.ms[a0] = v216 + (v215 - a1) * 1000
    return v215
end

local function lobbyMove(a0, a1, a2) --[[ Upvalues: v27 (copy), v36 (copy) ]]
    local v217 = a1
    if not v217 then
        local v218
        if v27.isDown("forward") then
            v218 = 1
        else
            v218 = 0
        end

        local v219
        if v27.isDown("back") then
            v219 = 1
        else
            v219 = 0
        end

        v217 = v218 - v219
    end

    local v220 = a2
    if not v220 then
        local v221
        if v27.isDown("left") then
            v221 = 1
        else
            v221 = 0
        end

        local v222
        if v27.isDown("right") then
            v222 = 1
        else
            v222 = 0
        end

        v220 = v221 - v222
    end

    local v223 = math.sqrt(v217 * v217 + v220 * v220)
    local v224 = math.min(v223, 1)
    if v224 < 0.05 then
        return nil
    end

    local v225 = v36.cameraYaw() + math.atan2(v220, v217)
    if a1 ~= nil then
        v217 = (v36.cameraYaw() - a0.yaw + 3.1415926535897931) % 6.2831853071795862 - 3.1415926535897931
        local yaw = a0.yaw
        local v226 = math.abs(v217)
        a0.yaw = yaw + (v226 < 0.034906585039886591 and v217 or v217 * 0.42)
        local v229 = v225 - a0.yaw
        local v230 = v224 * math.cos(v229)
        return v224, v230, v224 * math.sin(v229)
    end

    local v231 = (v225 - a0.yaw + 3.1415926535897931) % 6.2831853071795862 - 3.1415926535897931
    local v232 = math.abs(v231)
    if v232 < 0.034906585039886591 then
        a0.yaw = a0.yaw + v231
    else
        a0.yaw = a0.yaw + v231 * 0.42
    end

    v231 = v225 - a0.yaw
    local v233 = v224 * math.cos(v231)
    return v224, v233, v224 * math.sin(v231)
end

local function gameTick() --[[ Upvalues: v198 (ref), v35 (copy), clock (copy), v43 (copy), Shared (copy), v182 (copy), v27 (copy), v36 (copy), lobbyMove (copy), add (ref), v164 (ref), v28 (copy), v31 (copy), lavaTick (copy), v45 (copy), v37 (copy), v48 (copy), sendState (copy) ]]
    v198 = v198 + 1
    local state2 = v35.state
    local v234 = clock()
    local tick = v43.tick
    local v235
    if not (v35.state.crouching and Shared.sneakEyeHeight) then
        v235 = Shared.eyeHeight
    end

    local v236 = state2.y + v235
    local v237 = Vector3.new(state2.x, v236, state2.z)
    local state3 = v35.state
    tick(v237, CFrame.fromEulerAnglesYXZ(state3.pitch, state3.yaw, 0).LookVector)
    tick = v234
    v234 = clock()
    state3 = v182.ms["tick.interaction"] or 0
    v182.ms["tick.interaction"] = state3 + (v234 - tick) * 1000
    local v238, v239 = v27.analogMove()
    local v240 = {
        forward = v27.isDown("forward"),
        back = v27.isDown("back"),
        left = v27.isDown("left"),
        right = v27.isDown("right")
    }
    if v36.lobbyView and not v35.creative then
        local v241, v242, v243 = lobbyMove(state2, v238, v239)
        local v244 = {back = false, left = false, right = false}
        v244.forward = v241 ~= nil
        v240 = v244
        v238 = v242 or 0
        v239 = v243 or 0
    end

    local tick1 = v35.tick
    local v245 = {
        forward = v240.forward,
        back = v240.back,
        left = v240.left,
        right = v240.right,
        fwd = v238,
        strafe = v239,
        jump = v27.isDown("jump"),
        sneak = v27.isDown("sneak")
    }
    state2 = v27.isDown("sprint")
    local v248 = state2 and not add
    add = state2
    local v249
    if v36.lobbyView then
        v164 = false
        v249 = true
    else
        if v28.values.autoSprint then
            v249 = true
        else
            if not v28.values.toggleSprint then
                v164 = false
                v249 = state2
            else
                if v248 then
                    v164 = not v164
                end

                v249 = v164
            end
        end
    end

    v245.sprint = v249
    v245.using = v43.isUsing()
    v245.bowZoom = v43.isDrawing()
    tick1(v245)
    tick1 = v234
    v234 = clock()
    v248 = v182.ms["tick.movement"] or 0
    v182.ms["tick.movement"] = v248 + (v234 - tick1) * 1000
    v31.tick()
    local v250 = v234
    v234 = clock()
    v248 = v182.ms["tick.particles"] or 0
    v182.ms["tick.particles"] = v248 + (v234 - v250) * 1000
    lavaTick(v35.state)
    local v251 = v234
    v234 = clock()
    v248 = v182.ms["tick.lava"] or 0
    v182.ms["tick.lava"] = v248 + (v234 - v251) * 1000
    v45.tick()
    local v252 = v234
    v234 = clock()
    v248 = v182.ms["tick.arrows"] or 0
    v182.ms["tick.arrows"] = v248 + (v234 - v252) * 1000
    v37.tick()
    local v253 = v234
    v234 = clock()
    v248 = v182.ms["tick.characters"] or 0
    v182.ms["tick.characters"] = v248 + (v234 - v253) * 1000
    v36.tick()
    v48.tick()
    sendState()
    v240 = clock()
    v248 = v182.ms["tick.camera+hud+net"] or 0
    v182.ms["tick.camera+hud+net"] = v248 + (v240 - v234) * 1000
end

local v254 = Enum.RenderPriority.Camera.Value + 1
local v255 = 0
local TICK = v1.TICK
RunService:BindToRenderStep("BlockGame", v254, function(a0) --[[ Upvalues: v36 (copy), v255 (ref), TICK (copy), gameTick (copy), v182 (copy), clock (copy), v43 (copy), v35 (copy), Shared (copy), v37 (copy), v42 (copy), v31 (copy), v45 (copy), v46 (copy), v32 (copy), v33 (copy), v34 (copy), v48 (copy) ]]
    v36.applyMouse(a0)
    v255 = v255 + a0
    local v256 = 0
    while TICK <= v255 do
        v255 = v255 - TICK
        v256 = v256 + 1
        gameTick()
        if 10 <= v256 then
            v255 = 0
            break
        end
    end

    v256 = v255 / TICK
    local v257 = v182
    v257.frames = v257.frames + 1
    local v258 = clock()
    v36.update(v256)
    local render = v43.render
    local v259, v260, v261 = v35.renderPos(v256)
    local v262
    if not (v35.state.crouching and Shared.sneakEyeHeight) then
        v262 = Shared.eyeHeight
    end

    local v263 = v260 + v262
    local v264 = Vector3.new(v259, v263, v261)
    local state4 = v35.state
    render(v264, CFrame.fromEulerAnglesYXZ(state4.pitch, state4.yaw, 0).LookVector, v256)
    render = v258
    v258 = clock()
    local v265 = v182.ms["frame.camera+interaction"] or 0
    v182.ms["frame.camera+interaction"] = v265 + (v258 - render) * 1000
    v37.render(v256)
    local v266 = v258
    v258 = clock()
    v265 = v182.ms["frame.characters"] or 0
    v182.ms["frame.characters"] = v265 + (v258 - v266) * 1000
    v42.render(v256)
    local v267 = v258
    v258 = clock()
    v265 = v182.ms["frame.hand"] or 0
    v182.ms["frame.hand"] = v265 + (v258 - v267) * 1000
    v31.render(v256)
    local v268 = v258
    v258 = clock()
    v265 = v182.ms["frame.particles"] or 0
    v182.ms["frame.particles"] = v265 + (v258 - v268) * 1000
    v45.render(v256)
    v46.render(a0)
    local v269 = v258
    v258 = clock()
    v265 = v182.ms["frame.arrows+tnt"] or 0
    v182.ms["frame.arrows+tnt"] = v265 + (v258 - v269) * 1000
    v32.render(a0)
    local v270 = v258
    v258 = clock()
    v265 = v182.ms["frame.clouds"] or 0
    v182.ms["frame.clouds"] = v265 + (v258 - v270) * 1000
    v33.update()
    local v271 = v258
    v258 = clock()
    v265 = v182.ms["frame.fluid"] or 0
    v182.ms["frame.fluid"] = v265 + (v258 - v271) * 1000
    v34.update(workspace.CurrentCamera.CFrame.Position)
    local v272 = v258
    v258 = clock()
    v265 = v182.ms["frame.wind"] or 0
    v182.ms["frame.wind"] = v265 + (v258 - v272) * 1000
    v48.update(a0, v256)
    v256 = clock()
    v265 = v182.ms["frame.hud"] or 0
    v182.ms["frame.hud"] = v265 + (v256 - v258) * 1000
end)
if RunService:IsStudio() then

    local function tickCount() --[[ Upvalues: v198 (ref) ]]
        return v198
    end

    local function sprintLatch() --[[ Upvalues: v164 (ref) ]]
        return v164
    end

    local v273 = {
        Movement = v35,
        CameraController = v36,
        Interaction = v43,
        Input = v27,
        WorldClient = v30,
        Particles = v31,
        Clouds = v32,
        ArrowClient = v45,
        Hud = v48,
        Viewmodel = v42,
        CharacterAnimator = v37,
        CreativeMenu = v50,
        Menus = v49,
        remotes = v4,
        perf = v182,
        tickCount = tickCount,
        sprintLatch = sprintLatch
    }
    require(Parent.Dev.DebugHooks).init(v273)
end
