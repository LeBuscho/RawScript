local ok, err = pcall(function()
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")

repeat task.wait(0.05) until Players.LocalPlayer
local LocalPlayer = Players.LocalPlayer

local Rayfield
for _ = 1, 5 do
local ran, result = pcall(function()
return loadstring(game:HttpGet("https://sirius.menu/gen2"))()
end)
if ran and result then Rayfield = result break end
task.wait(0.4)
end
assert(Rayfield, "UI-Provider nicht erreichbar")

local Window = Rayfield:CreateWindow({
name = "Universal FE & Vehicle Suite",
subtitle = "v2.7 Schutz, Ram & Riviera | Gen2",
theme = "amethyst",
sidebarLayout = true,
configuration = {
autoSave = true,
autoLoad = true,
fileName = "UniversalFEVehicleSuite_v27",
},
})

task.wait(0.5)
pcall(function()
Window:CreateTag({
text = "v2.7 GESCHÜTZT",
color = Color3.fromRGB(168, 110, 246),
})
end)

local function getChar() return LocalPlayer.Character end
local function getRoot()
local char = getChar()
return char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
end
local function getHum()
local char = getChar()
return char and char:FindFirstChildOfClass("Humanoid")
end
local function getSeat()
local hum = getHum()
return hum and hum.SeatPart or nil
end
local function getVehicle()
local seat = getSeat()
if not seat then return nil end
local model = seat:FindFirstAncestorOfClass("Model")
while model and model.Parent and model.Parent:IsA("Model") and model.Parent ~= workspace do
if model.Parent:FindFirstChildWhichIsA("VehicleSeat", true) then
model = model.Parent
else
break
end
end
return model
end
local function getMovePart(model)
if not model then return nil end
return model.PrimaryPart
or model:FindFirstChildWhichIsA("VehicleSeat", true)
or model:FindFirstChildWhichIsA("Seat", true)
or model:FindFirstChildWhichIsA("BasePart", true)
end
local function getDriverSeat(vehicle)
if not vehicle then return nil end
return vehicle:FindFirstChildWhichIsA("VehicleSeat", true)
end

local function isWheelPart(part)
if not part or not part:IsA("BasePart") then return false end
local lowerName = string.lower(part.Name)
if string.find(lowerName, "wheel") or string.find(lowerName, "tire")
or string.find(lowerName, "tyre") or string.find(lowerName, "reifen")
or string.find(lowerName, "rad") or string.find(lowerName, "rim")
or string.find(lowerName, "felge") then
return true
end
local parent = part.Parent
while parent and parent ~= workspace do
local pName = string.lower(parent.Name)
if string.find(pName, "wheel") or string.find(pName, "tire")
or string.find(pName, "tyre") or string.find(pName, "wheels") then
return true
end
if parent:IsA("Model") and parent:FindFirstChildWhichIsA("VehicleSeat", true) then break end
parent = parent.Parent
end
for _, joint in ipairs(part:GetJoints()) do
if joint:IsA("HingeConstraint") or joint:IsA("CylindricalConstraint")
or joint:IsA("Motor") or joint:IsA("Motor6D") then
if part.Shape == Enum.PartType.Cylinder or part:IsA("MeshPart") then
local size = part.Size
if math.abs(size.Y - size.Z) = minTargetSpeed
end
if isPlayer or isNPC then return true end
local movePart = getMovePart(model)
return movePart and movePart.AssemblyLinearVelocity.Magnitude >= minTargetSpeed
end

local function isVehicleTouchingTarget(vehicle)
if not vehicle or not vehicle.Parent then return false end
local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local filter = { vehicle }
if getChar() then table.insert(filter, getChar()) end
params.FilterDescendantsInstances = filter
for _, part in ipairs(vehicle:GetDescendants()) do
if part:IsA("BasePart") and part.CanTouch then
local parts = workspace:GetPartsInPart(part, params)
for _, hit in ipairs(parts) do
if resolveTarget(hit, vehicle) then return true end
end
end
end
return false
end

local function setModelAnchored(model, anchored)
if not model then return end
for _, part in ipairs(model:GetDescendants()) do
if part:IsA("BasePart") then
pcall(function() part.Anchored = anchored end)
end
end
end

local function zeroVelocity(model)
if not model then return end
for _, part in ipairs(model:GetDescendants()) do
if part:IsA("BasePart") then
pcall(function()
part.AssemblyLinearVelocity = Vector3.zero
part.AssemblyAngularVelocity = Vector3.zero
end)
end
end
end

local function getFlyDirection()
local camera = workspace.CurrentCamera
local dir = camera and camera.CFrame.LookVector or Vector3.zero
dir = Vector3.new(dir.X, 0, dir.Z)
return dir.Magnitude >= 0.05 and dir.Unit or Vector3.new(0, 1, 0)
end

local function reenterSeat()
if not autoReenterOn or not flingSeat or not flingSeat.Parent then return end
local hum = getHum()
local char = getChar()
if not hum or not char then return end
task.spawn(function()
task.wait(0.1)
if not flingSeat or not flingSeat.Parent then return end
if getRoot() then
char:PivotTo(flingSeat.CFrame * CFrame.new(0, 1.5, 0))
end
task.wait(0.05)
pcall(function() flingSeat:Sit(hum) end)
end)
end

local function resetAll(char)
if char then
setModelAnchored(char, false)
zeroVelocity(char)
end
if flingVehicle and flingVehicle.Parent then
zeroVelocity(flingVehicle)
setModelAnchored(flingVehicle, false)
if savedVehicleCFrame then
pcall(function() flingVehicle:PivotTo(savedVehicleCFrame) end)
end
end
reenterSeat()
state = "idle"
savedVehicleCFrame = nil
end

local flingStat
local function triggerVehicleFling(vehicle)
if state ~= "idle" or not flingModeOn then return end
if not isVehicleTouchingTarget(vehicle) then return end
local hum = getHum()
local char = getChar()
local movePart = getMovePart(vehicle)
if not hum or not char or not movePart then return end
flingVehicle = vehicle
flingSeat = hum.SeatPart
savedVehicleCFrame = vehicle:GetPivot()
totalFlings += 1
if flingStat then pcall(function() flingStat:Set(totalFlings) end) end
pcall(function() hum.Sit = false end)
setModelAnchored(char, true)
task.defer(function()
if not flingModeOn or not vehicle.Parent then
resetAll(char)
return
end
pcall(function()
movePart.Anchored = false
movePart.AssemblyLinearVelocity = getFlyDirection() * flingVelocity
end)
state = "velocity"
velocityStartTime = os.clock()
end)
end

local function bindTouchDetection()
disconnectTouchConns()
local vehicle = getVehicle()
if not vehicle then return end
for _, part in ipairs(vehicle:GetDescendants()) do
if part:IsA("BasePart") then
local conn = part.Touched:Connect(function(hit)
if not flingModeOn or state ~= "idle" then return end
if resolveTarget(hit, vehicle) then
triggerVehicleFling(vehicle)
end
end)
table.insert(touchConns, conn)
end
end
touchConnsVehicle = vehicle
end

local function flingTick()
if not flingModeOn then return end
local char = getChar()
local now = os.clock()
if state == "idle" then
if not getVehicle() and touchConnsVehicle then
disconnectTouchConns()
end
return
end
if not flingVehicle or not flingVehicle.Parent then
resetAll(char)
return
end
if state == "velocity" then
if char then zeroVelocity(char) end
local movePart = getMovePart(flingVehicle)
if movePart and isVehicleTouchingTarget(flingVehicle) then
if now - velocityStartTime >= velocityDuration then
zeroVelocity(flingVehicle)
setModelAnchored(flingVehicle, true)
state = "anchored"
end
else
resetAll(char)
end
elseif state == "anchored" then
if not isVehicleTouchingTarget(flingVehicle) then
resetAll(char)
end
end
end

local function stopFlingMode()
flingModeOn = false
disconnectTouchConns()
resetAll(getChar())
flingVehicle = nil
flingSeat = nil
end

local function restoreAntiFlingParts()
for part, orig in pairs(antiFlingCache) do
if part and part.Parent then
pcall(function() part.CanCollide = orig end)
end
end
table.clear(antiFlingCache)
end

local function protectionTick()
local char = getChar()
local root = getRoot()
local hum = getHum()
local myVehicle = getVehicle()
if antiDyingOn and hum then
pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
if hum.Health  0 then
hum.Health = hum.MaxHealth
elseif hum.Health  35
or tRoot.AssemblyLinearVelocity.Magnitude > 140 then
isThreat = true
end
end
for _, part in ipairs(plr.Character:GetDescendants()) do
if part:IsA("BasePart") then
if isThreat then
if antiFlingCache[part] == nil then
antiFlingCache[part] = part.CanCollide
end
part.CanCollide = false
part.AssemblyAngularVelocity = Vector3.zero
elseif antiFlingCache[part] ~= nil then
part.CanCollide = antiFlingCache[part]
antiFlingCache[part] = nil
end
end
end
end
end
if root and not walkFlingOn and not playerFlingAuraOn and not playerSpinOn and not playerFlyOn and state == "idle" then
if root.AssemblyAngularVelocity.Magnitude > 40 then
root.AssemblyAngularVelocity = Vector3.zero
end
if root.AssemblyLinearVelocity.Magnitude > 220 and (not hum or not hum.Sit) then
root.AssemblyLinearVelocity = Vector3.zero
end
end
if myVehicle and state == "idle" and not vehicleSpinOn and not vehicleFlyOn then
local movePart = getMovePart(myVehicle)
if movePart and movePart.AssemblyAngularVelocity.Magnitude > 35 then
zeroVelocity(myVehicle)
end
end
elseif next(antiFlingCache) ~= nil then
restoreAntiFlingParts()
end
end

local function restoreNoclipParts()
for part, orig in pairs(noclipOriginalCollide) do
if part and part.Parent then
pcall(function() part.CanCollide = orig end)
end
end
table.clear(noclipOriginalCollide)
end

local function restorePlayerNoclip()
for part, orig in pairs(playerNoclipCache) do
if part and part.Parent then
pcall(function() part.CanCollide = orig end)
end
end
table.clear(playerNoclipCache)
end

local function restoreVehicleColors()
for part, orig in pairs(originalVehicleColors) do
if part and part.Parent then
pcall(function() part.Color = orig end)
end
end
table.clear(originalVehicleColors)
end

local function unfreezeVehicle()
for part, orig in pairs(frozenVehicleParts) do
if part and part.Parent then
pcall(function() part.Anchored = orig end)
end
end
table.clear(frozenVehicleParts)
end

local function vehicleNoclipTick()
if not vehicleNoclipOn then
if next(noclipOriginalCollide) ~= nil then
restoreNoclipParts()
end
return
end
local vehicle = getVehicle()
local char = getChar()
if vehicle then
for _, part in ipairs(vehicle:GetDescendants()) do
if part:IsA("BasePart") and not isWheelPart(part) then
if noclipOriginalCollide[part] == nil then
noclipOriginalCollide[part] = part.CanCollide
end
part.CanCollide = false
end
end
end
if char then
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
if noclipOriginalCollide[part] == nil then
noclipOriginalCollide[part] = part.CanCollide
end
part.CanCollide = false
end
end
end
end

local function isKeyHeld(bind)
if not bind or bind == Enum.KeyCode.Unknown then return false end
if bind.EnumType == Enum.KeyCode then
return UserInputService:IsKeyDown(bind)
elseif bind.EnumType == Enum.UserInputType then
return UserInputService:IsMouseButtonPressed(bind)
end
return false
end

local function matchesBind(input, bind)
if not bind or bind == Enum.KeyCode.Unknown then return false end
if bind.EnumType == Enum.KeyCode then
return input.KeyCode == bind
elseif bind.EnumType == Enum.UserInputType then
return input.UserInputType == bind
end
return false
end

local lastHornTime = 0

local function vehicleExtrasTick()
local vehicle = getVehicle()
local root = getRoot()
if antiVoidOn then
local fallHeight = workspace.FallenPartsDestroyHeight + 35
if vehicle then
local movePart = getMovePart(vehicle)
if movePart then
if movePart.Position.Y > fallHeight + 25 then
lastSafeCFrame = vehicle:GetPivot()
elseif movePart.Position.Y  fallHeight + 25 then
lastSafeCFrame = root.CFrame
elseif root.Position.Y  0.25 then
lastHornTime = os.clock()
for _, desc in ipairs(vehicle:GetDescendants()) do
if desc:IsA("Sound") and string.find(string.lower(desc.Name), "horn") then
pcall(function() desc:Play() end)
end
end
end
if vehicleGravityScale ~= 1 and state == "idle" then
local extraForce = (1 - vehicleGravityScale) * workspace.Gravity
local vel = movePart.AssemblyLinearVelocity
movePart.AssemblyLinearVelocity = Vector3.new(vel.X, vel.Y + (extraForce * 0.016), vel.Z)
end
if vehicleFlyOn and state == "idle" then
local cam = workspace.CurrentCamera
local moveDir = Vector3.zero
if cam then
local look = cam.CFrame.LookVector
local right = cam.CFrame.RightVector
if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += look end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= look end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += right end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= right end
if UserInputService:IsKeyDown(Enum.KeyCode.E) then moveDir += Vector3.new(0, 1, 0) end
if UserInputService:IsKeyDown(Enum.KeyCode.Q) then moveDir -= Vector3.new(0, 1, 0) end
end
movePart.AssemblyLinearVelocity = moveDir.Magnitude > 0 and (moveDir.Unit * vehicleFlySpeed) or Vector3.new(0, 0.5, 0)
movePart.AssemblyAngularVelocity = Vector3.zero
if cam then
local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
if flatLook.Magnitude > 0.05 then
local pos = vehicle:GetPivot().Position
vehicle:PivotTo(CFrame.lookAt(pos, pos + flatLook.Unit))
end
end
return
end
if vehicleSpinOn and state == "idle" then
movePart.AssemblyAngularVelocity = Vector3.new(0, vehicleSpinSpeed, 0)
end
if vehicleDriftOn and state == "idle" then
local rightVec = movePart.CFrame.RightVector
local vel = movePart.AssemblyLinearVelocity
local lateralSpeed = vel:Dot(rightVec)
if math.abs(lateralSpeed) > 2 then
movePart.AssemblyLinearVelocity = vel + (rightVec * lateralSpeed * 0.03)
end
end
if autoFlipOn and state == "idle" then
local upVector = movePart.CFrame.UpVector
if upVector.Y = (1 / autoClickerCPS) then
lastAutoClick = os.clock()
pcall(function()
local vir = game:GetService("VirtualInputManager")
if vir then
vir:SendMouseButtonEvent(0, 0, 0, true, game, 0)
vir:SendMouseButtonEvent(0, 0, 0, false, game, 0)
end
end)
end
if selfGlowOn then
local char = getChar()
if char and (not glowHighlight or not glowHighlight.Parent) then
pcall(function()
glowHighlight = Instance.new("Highlight")
glowHighlight.Name = "SuiteSelfGlow"
glowHighlight.FillColor = Color3.fromRGB(168, 110, 246)
glowHighlight.OutlineColor = Color3.new(1, 1, 1)
glowHighlight.FillTransparency = 0.6
glowHighlight.OutlineTransparency = 0
glowHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
glowHighlight.Adornee = char
glowHighlight.Parent = char
end)
end
end
if ultraZoomOn then
LocalPlayer.CameraMaxZoomDistance = ultraZoomValue
elseif LocalPlayer.CameraMaxZoomDistance ~= 128 then
LocalPlayer.CameraMaxZoomDistance = originalZoom
end
end

-- Blockt NX_ZoneWarn und NX_FallDamage (verhindert Warn-UI & Fallschaden-Events)
local function setupEventBlocks()
task.spawn(function()
pcall(function()
local rs = game:GetService("ReplicatedStorage")
local zone = rs:FindFirstChild("NX_ZoneWarn")
if zone and zone:IsA("RemoteEvent") then
zone.OnClientEvent:Connect(function() end)
end
end)
end)
task.spawn(function()
pcall(function()
local rs = game:GetService("ReplicatedStorage")
local fall = rs:FindFirstChild("NX_FallDamage")
if fall and fall:IsA("RemoteEvent") then
fall.OnClientEvent:Connect(function() end)
end
end)
end)
end
setupEventBlocks()

local function rivieraTick()
if not rivieraStaminaOn then return end
local now = os.clock()
if now - rivieraLastStamina  0 and (moveDir.Unit * playerFlySpeed) or Vector3.new(0, 0.2, 0)
end
if playerSpinOn and not hum.Sit then
root.AssemblyAngularVelocity = Vector3.new(0, playerSpinSpeed, 0)
end
if playerOrbitOn and not hum.Sit then
local targetPlr = findPlayerByPartialName(playerOrbitTarget)
local targetRoot = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
if targetRoot then
orbitAngle += dt * playerOrbitSpeed
local offset = Vector3.new(math.cos(orbitAngle) * playerOrbitDist, 1.5, math.sin(orbitAngle) * playerOrbitDist)
root.CFrame = CFrame.lookAt(targetRoot.Position + offset, targetRoot.Position)
root.AssemblyLinearVelocity = Vector3.zero
end
end
local autoAuraActive = false
if playerFlingAuraOn and not hum.Sit then
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
if tRoot and (tRoot.Position - root.Position).Magnitude  0 then
local dist = myRoot and math.floor((tRoot.Position - myRoot.Position).Magnitude) or 0
if dist  0 then
freecamPos += moveVec.Unit * freecamSpeed * dt
end
cam.CFrame = CFrame.new(freecamPos) * rotCFrame
end
end

local lastChatTime = 0
local lastPromptTime = 0
local function utilityTick()
local now = os.clock()
if autoPromptOn and now - lastPromptTime > 0.3 then
lastPromptTime = now
local root = getRoot()
if root then
for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA("ProximityPrompt") and desc.Enabled then
local parentPart = desc.Parent and (desc.Parent:IsA("BasePart") and desc.Parent or desc.Parent:FindFirstChildWhichIsA("BasePart", true))
if parentPart and (parentPart.Position - root.Position).Magnitude = chatSpamDelay then
lastChatTime = now
pcall(function()
local tcs = game:GetService("TextChatService")
if tcs.ChatVersion == Enum.ChatVersion.TextChatService then
local channel = tcs.TextChannels:FindFirstChild("RBXGeneral")
if channel then
channel:SendAsync(chatSpamText)
end
else
local rep = game:GetService("ReplicatedStorage")
local say = rep:FindFirstChild("DefaultChatSystemChatEvents")
if say and say:FindFirstChild("SayMessageRequest") then
say.SayMessageRequest:FireServer(chatSpamText, "All")
end
end
end)
end
end

local function executeUnload()
if unloaded then return end
unloaded = true
walkFlingOn = false
vehicleNoclipOn = false
vehicleFlyOn = false
playerFlyOn = false
playerNoclipOn = false
playerEspOn = false
vehicleEspOn = false
freecamOn = false
chatSpamOn = false
antiFlingOn = false
antiDyingOn = false
antiFallDamageOn = false
moonGravityOn = false
cameraSpinOn = false
autoClickerOn = false
playerTrailOn = false
selfGlowOn = false
ultraZoomOn = false
vehicleFreezeOn = false
rivieraStaminaOn = false
disablePassengerDrive()
disableSeatKickProtect()
disableTrail()
if glowHighlight then pcall(function() glowHighlight:Destroy() end) glowHighlight = nil end
unfreezeVehicle()
workspace.Gravity = originalGravity
LocalPlayer.CameraMaxZoomDistance = originalZoom
restoreNoclipParts()
restorePlayerNoclip()
restoreAntiFlingParts()
restoreVehicleColors()
stopFlingMode()
if waterPlatform then
pcall(function() waterPlatform:Destroy() end)
end
local hum = getHum()
if hum then
pcall(function()
hum.WalkSpeed = 16
hum.JumpPower = 50
hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
end)
end
local cam = workspace.CurrentCamera
if cam then
cam.CameraType = Enum.CameraType.Custom
cam.FieldOfView = 70
end
Lighting.Brightness = origLighting.Brightness
Lighting.ClockTime = origLighting.ClockTime
Lighting.FogEnd = origLighting.FogEnd
Lighting.GlobalShadows = origLighting.GlobalShadows
Lighting.Ambient = origLighting.Ambient
pcall(function() espFolder:Destroy() end)
for _, conn in ipairs(mainConnections) do
pcall(function() conn:Disconnect() end)
end
mainConnections = {}
pcall(function() Window:Unload() end)
end

Window:CreateSection({ name = "Schutz & Fling" })
local ProtectionTab = Window:CreateTab({ name = "Protection", icon = "shield" })
local FlingTab = Window:CreateTab({ name = "Vehicle Fling", icon = "zap" })
local VehicleTab = Window:CreateTab({ name = "Fahrzeug Mods", icon = "car" })
Window:CreateSection({ name = "Spieler, Welt & Fun" })
local PlayerTab = Window:CreateTab({ name = "Spieler FE", icon = "user" })
local ESPTab = Window:CreateTab({ name = "ESP & Visuals", icon = "eye" })
local WorldTab = Window:CreateTab({ name = "World & Server", icon = "globe" })
local FunTab = Window:CreateTab({ name = "Extras & Fun", icon = "party-popper" })
local RivieraTab = Window:CreateTab({ name = "Italian Riviera", icon = "palmtree" })
local TeleportTab = Window:CreateTab({ name = "Teleport (TP)", icon = "map-pin" })
local SettingsTab = Window:CreateTab({ name = "Settings", icon = "settings" })

ProtectionTab:CreateSection({ name = "Überleben & Anti-Exploit" })
ProtectionTab:CreateToggle({
name = "Anti-Fling (Spieler & Auto)",
description = "Deaktiviert Kollision mit fremden Flingern und dämpft fremde Rotations-Spitzen.",
flag = "ProtAntiFling",
value = true,
callback = function(value)
antiFlingOn = value
if not value then restoreAntiFlingParts() end
end,
})
ProtectionTab:CreateToggle({
name = "Anti-Fall-Damage",
description = "Bremst hohe Fallgeschwindigkeiten kurz vor dem Boden automatisch ab.",
flag = "ProtAntiFall",
value = true,
callback = function(value)
antiFallDamageOn = value
end,
})
ProtectionTab:CreateToggle({
name = "Anti-Dying / Godmode (Client)",
description = "Blockiert den Dead-State und hält deine Gesundheit auf Maximum.",
flag = "ProtAntiDying",
value = false,
callback = function(value)
antiDyingOn = value
end,
})
ProtectionTab:CreateToggle({
name = "Anti-Ragdoll & Anti-Stun",
description = "Verhindert Umfallen und Ragdoll-Zustände.",
flag = "ProtAntiRagdoll",
value = true,
callback = function(value)
antiRagdollOn = value
end,
})
ProtectionTab:CreateToggle({
name = "Anti-Void Schutz",
description = "Teleportiert dich und dein Auto zurück, falls ihr unter die Map fallt.",
flag = "ProtAntiVoid",
value = true,
callback = function(value)
antiVoidOn = value
end,
})

ProtectionTab:CreateSection({ name = "Event-Blocker (NX)" })
ProtectionTab:CreateToggle({
name = "NX_ZoneWarn blocken",
description = "Blockiert das ZoneWarn-Remote komplett (kein Warn-UI mehr).",
flag = "ProtBlockZoneWarn",
value = true,
callback = function(value)
blockZoneWarnOn = value
end,
})
ProtectionTab:CreateToggle({
name = "NX_FallDamage blocken",
description = "Blockiert das FallDamage-Remote komplett (kein Fallschaden mehr).",
flag = "ProtBlockFallDamage",
value = true,
callback = function(value)
blockFallDamageOn = value
end,
})

FlingTab:CreateSection({ name = "Live Telemetrie" })
local statRow = FlingTab:CreateGroup({ direction = "row" })
flingStat = statRow:CreateStat({
name = "Ausgelöste Flings",
icon = "zap",
value = 0,
compact = true,
})
local vehicleStatusStat = statRow:CreateStat({
name = "Geschwindigkeit",
icon = "gauge",
suffix = " st/s",
value = 0,
compact = true,
})

FlingTab:CreateSection({ name = "Vehicle Touch Fling (Ram-Modus)" })
local vehicleToggle = FlingTab:CreateToggle({
name = "Vehicle Touch Fling",
description = "Rammt erkannte Ziele mit hoher Geschwindigkeit weg und setzt dein Auto danach sauber zurück.",
flag = "VehicleTouchFling",
value = false,
callback = function(value)
if value then
flingModeOn = true
else
stopFlingMode()
end
end,
})
FlingTab:CreateDropdown({
name = "Ziel-Filter",
flag = "FlingTargetFilter",
options = { "Alle", "Nur Spieler", "Spieler & NPCs", "Nur Fahrzeuge" },
value = "Alle",
callback = function(val)
flingTargetMode = val
end,
})
FlingTab:CreateToggle({
name = "Auto wieder einsteigen",
flag = "AutoReenterSeat",
value = true,
callback = function(value)
autoReenterOn = value
end,
})
FlingTab:CreateSlider({
name = "Fling Velocity",
flag = "FlingVelocity",
range = { 100, 6000 },
increment = 100,
value = 1600,
callback = function(value)
flingVelocity = value
end,
})
FlingTab:CreateSlider({
name = "Velocity Dauer (Sek)",
flag = "VelocityDuration",
range = { 0.01, 0.5 },
increment = 0.01,
value = 0.1,
callback = function(value)
velocityDuration = value
end,
})
FlingTab:CreateSlider({
name = "Min Ziel-Geschwindigkeit",
flag = "MinTargetSpeed",
range = { 0, 50 },
increment = 1,
value = 5,
callback = function(value)
minTargetSpeed = value
end,
})

VehicleTab:CreateSection({ name = "Fremde Fahrzeuge" })
VehicleTab:CreateToggle({
name = "Seat-Kick-Schutz (Fahrersitz halten)",
description = "Retry-Loop: versucht so lange, dich in den gemerkten Fahrersitz zurückzusetzen, bis es klappt.",
flag = "SeatKickProtect",
value = false,
callback = function(value)
if value then
seatKickProtectOn = true
else
disableSeatKickProtect()
end
end,
})

VehicleTab:CreateSection({ name = "Beifahrer fahren" })
VehicleTab:CreateToggle({
name = "Beifahrer fahren (Passenger Drive)",
description = "Steuere das Fahrzeug, während du visuell auf dem Beifahrersitz sitzt.",
flag = "PassengerDrive",
value = false,
callback = function(value)
if value then
passengerDriveOn = true
else
disablePassengerDrive()
end
end,
})

VehicleTab:CreateSection({ name = "Kollision & Flug" })
local noclipToggle = VehicleTab:CreateToggle({
name = "Vehicle Noclip (Ohne Reifen)",
description = "Karosserie & Charakter haben kein Noclip, aber Reifen behalten ihre Kollision.",
flag = "VehicleNoclip",
value = false,
callback = function(value)
vehicleNoclipOn = value
if not value then restoreNoclipParts() end
end,
})
local flyToggle = VehicleTab:CreateToggle({
name = "Vehicle Fly (WASD + E/Q)",
description = "Freies Fliegen mit dem Fahrzeug in Blickrichtung.",
flag = "VehicleFly",
value = false,
callback = function(value)
vehicleFlyOn = value
if not value and getVehicle() then
zeroVelocity(getVehicle())
end
end,
})
VehicleTab:CreateSlider({
name = "Vehicle Fly Speed",
flag = "VehicleFlySpeed",
range = { 20, 400 },
increment = 10,
value = 90,
callback = function(value)
vehicleFlySpeed = value
end,
})
VehicleTab:CreateToggle({
name = "Auf Wasser fahren (Water Drive)",
description = "Erzeugt unsichtbare Plattformen unter deinen Rädern auf Wasser.",
flag = "VehicleWaterDrive",
value = false,
callback = function(value)
vehicleWaterDriveOn = value
end,
})

VehicleTab:CreateSection({ name = "Speed & Handling" })
VehicleTab:CreateToggle({
name = "Speed Boost (Halten)",
flag = "VehicleBoost",
value = false,
callback = function(value)
vehicleBoostOn = value
end,
})
VehicleTab:CreateSlider({
name = "Boost Geschwindigkeit",
flag = "VehicleBoostSpeed",
range = { 50, 600 },
increment = 10,
value = 150,
callback = function(value)
vehicleBoostSpeed = value
end,
})
VehicleTab:CreateToggle({
name = "Instant Handbremse (Halten)",
flag = "VehicleBrake",
value = false,
callback = function(value)
vehicleBrakeOn = value
end,
})
VehicleTab:CreateToggle({
name = "Vehicle Jump",
flag = "VehicleJump",
value = false,
callback = function(value)
vehicleJumpOn = value
end,
})
VehicleTab:CreateSlider({
name = "Vehicle Jump Höhe",
flag = "VehicleJumpPower",
range = { 20, 250 },
increment = 5,
value = 65,
callback = function(value)
vehicleJumpPower = value
end,
})
VehicleTab:CreateToggle({
name = "Drift Assist",
description = "Verstärkt seitliches Driften in Kurven.",
flag = "VehicleDrift",
value = false,
callback = function(value)
vehicleDriftOn = value
end,
})
VehicleTab:CreateSlider({
name = "Fahrzeug Schwerkraft-Faktor",
flag = "VehicleGravScale",
range = { 0.1, 2.5 },
increment = 0.1,
value = 1,
callback = function(value)
vehicleGravityScale = value
end,
})

VehicleTab:CreateSection({ name = "Schutz & Fun Mods" })
VehicleTab:CreateToggle({
name = "Auto-Flip (Umkipp-Schutz)",
flag = "AutoFlip",
value = false,
callback = function(value)
autoFlipOn = value
end,
})
VehicleTab:CreateToggle({
name = "Vehicle Tornado Spin",
description = "Lässt dein Auto extrem schnell rotieren.",
flag = "VehicleSpin",
value = false,
callback = function(value)
vehicleSpinOn = value
end,
})
VehicleTab:CreateSlider({
name = "Tornado Spin Speed",
flag = "VehicleSpinSpeed",
range = { 5, 100 },
increment = 5,
value = 25,
callback = function(value)
vehicleSpinSpeed = value
end,
})
VehicleTab:CreateToggle({
name = "Rainbow Fahrzeug (Client)",
flag = "VehicleRainbow",
value = false,
callback = function(value)
vehicleRainbowOn = value
end,
})
VehicleTab:CreateToggle({
name = "Hupe Spammen (Horn Spam)",
flag = "VehicleHornSpam",
value = false,
callback = function(value)
vehicleHornSpamOn = value
end,
})
VehicleTab:CreateButton({
name = "180° Wendemanöver",
callback = function()
local v = getVehicle()
if v then
v:PivotTo(v:GetPivot() * CFrame.Angles(0, math.pi, 0))
end
end,
})
VehicleTab:CreateButton({
name = "Nächstes leeres Fahrzeug besetzen",
callback = function()
local hum = getHum()
local root = getRoot()
if not hum or not root then return end
local bestSeat, bestDist
for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA("VehicleSeat") and not desc.Occupant then
local d = (desc.Position - root.Position).Magnitude
if not bestDist or d = 0.2 and vehicleStatusStat then
lastStatUpdate = now
local movePart = vehicle and getMovePart(vehicle) or getRoot()
local spd = movePart and math.floor(movePart.AssemblyLinearVelocity.Magnitude) or 0
pcall(function() vehicleStatusStat:Set(spd) end)
end
end))

table.insert(mainConnections, LocalPlayer.CharacterAdded:Connect(function()
task.wait(1)
if not unloaded then
vehicleToggle:Set(false)
walkToggle:Set(false)
flyToggle:Set(false)
playerFlyToggle:Set(false)
playerNoclipToggle:Set(false)
passengerDriveOn = false
passengerOriginalSeat = nil
seatKickProtectOn = false
seatKickTrackedVehicle = nil
seatKickTrackedSeat = nil
seatKickReclaiming = false
trailObject = nil
glowHighlight = nil
restoreNoclipParts()
restorePlayerNoclip()
end
end))

pcall(function()
Window:Toast({
title = "FE & Vehicle Suite v2.7 Geladen",
subtitle = "Protection, Ram-Fling, Italian Riviera & Teleport aktiv",
icon = "sparkles",
})
end)
end)

if not ok then
warn("[FE & Vehicle Suite v2.7 Fehler] " .. tostring(err))
end

local ok, err = pcall(function()
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")

repeat task.wait(0.05) until Players.LocalPlayer
local LocalPlayer = Players.LocalPlayer

local Rayfield
for _ = 1, 5 do
local ran, result = pcall(function()
return loadstring(game:HttpGet("https://sirius.menu/gen2"))()
end)
if ran and result then Rayfield = result break end
task.wait(0.4)
end
assert(Rayfield, "UI-Provider nicht erreichbar")

local Window = Rayfield:CreateWindow({
name = "Universal FE & Vehicle Suite",
subtitle = "v3.1 Riviera Master | Gen2",
theme = "amethyst",
sidebarLayout = true,
configuration = { autoSave = true, autoLoad = true, fileName = "UniversalFEVehicleSuite_v31" },
})

task.wait(0.5)
pcall(function() Window:CreateTag({ text = "v3.1 RIVIERA", color = Color3.fromRGB(168, 110, 246) }) end)

local function getChar() return LocalPlayer.Character end
local function getRoot()
local char = getChar()
return char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
end
local function getHum()
local char = getChar()
return char and char:FindFirstChildOfClass("Humanoid")
end
local function getSeat()
local hum = getHum()
return hum and hum.SeatPart or nil
end
local function getVehicle()
local seat = getSeat()
if not seat then return nil end
local model = seat:FindFirstAncestorOfClass("Model")
while model and model.Parent and model.Parent:IsA("Model") and model.Parent ~= workspace do
if model.Parent:FindFirstChildWhichIsA("VehicleSeat", true) then model = model.Parent else break end
end
return model
end
local function getMySpawnedCar()
local folder = workspace:FindFirstChild("NX_SpawnedCars")
if not folder then return nil end
for _, car in ipairs(folder:GetChildren()) do
local seat = car:FindFirstChildWhichIsA("VehicleSeat", true)
if seat and seat.Occupant then
local plr = Players:GetPlayerFromCharacter(seat.Occupant.Parent)
if plr == LocalPlayer then return car end
end
end
return nil
end
local function getMovePart(model)
if not model then return nil end
return model.PrimaryPart or model:FindFirstChildWhichIsA("VehicleSeat", true) or model:FindFirstChildWhichIsA("BasePart", true)
end

local RS = game:GetService("ReplicatedStorage")
local function carDealerRemote(name)
local remotes = RS:FindFirstChild("NX_CarDealerRemotes")
return remotes and remotes:FindFirstChild(name)
end

local flingModeOn, flingVelocity, velocityDuration, autoReenterOn, minTargetSpeed = false, 1600, 0.1, true, 5
local flingTargetMode, totalFlings = "Alle", 0
local antiFlingOn, antiFallDamageOn, antiDyingOn, antiRagdollOn, antiVoidOn = true, true, false, true, true

local vehicleNoclipOn, vehicleBoostOn, vehicleBoostSpeed = false, false, 150
local vehicleBrakeOn, vehicleJumpOn, vehicleJumpPower = false, false, 65
local vehicleFlyOn, vehicleFlySpeed = false, 90
local autoFlipOn, vehicleSpinOn, vehicleSpinSpeed, vehicleGravityScale = false, false, 25, 1
local vehicleRainbowOn, vehicleWaterDriveOn, vehicleDriftOn, vehicleHornSpamOn, vehicleFreezeOn = false, false, false, false, false
local indestructibleCarOn = false
local suspensionLiftOn, suspensionOffsetY, suspensionCache = false, 0, {}
local wheelScaleOn, wheelScaleValue, wheelScaleCache = false, 1.3, {}

local rivieraStaminaOn = false
local rivieraLastStamina = 0
local rivieraAutoRespawn = false
local rivieraLastSpawnName = "Torino Koala Urban"
local rivieraLastHealth = 0

local blockZoneWarnOn, blockFallDamageOn = true, true

local playerSpeedOn, playerWalkSpeed = false, 32
local playerJumpOn, playerJumpPower, playerInfJumpOn = false, 75, false
local playerNoclipOn, playerFlyOn, playerFlySpeed = false, false, 60
local playerSpinOn, playerSpinSpeed, playerSwimAirOn = false, 30, false

local fullbrightOn, noFogOn = false, false

local mainConnections, unloaded = {}, false
local savedPosition = nil
local originalGravity = workspace.Gravity
local lastSafeCFrame = nil
local noclipOriginalCollide, playerNoclipCache, antiFlingCache = {}, {}, {}
local originalVehicleColors, frozenVehicleParts, waterPlatform = {}, {}, nil
local lastHornTime = 0
local origLighting = {
Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd,
GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
}

local function rivieraSpawnOnce(carName)
return pcall(function()
local ev = carDealerRemote("ToggleSpawn")
if ev then ev:InvokeServer(carName) end
end)
end

local function rivieraSpawnCar(carName, times)
rivieraLastSpawnName = carName
if not times then times = 1 end
task.spawn(function()
for i = 1, times do
local okSpawn = rivieraSpawnOnce(carName)
pcall(function()
Window:Toast({
title = "Italian Riviera",
subtitle = okSpawn and (carName .. " wird gespawnt (" .. i .. "/" .. times .. ")") or "Spawn fehlgeschlagen",
icon = okSpawn and "car" or "triangle-alert",
})
end)
task.wait(0.2)
end
end)
end

local function rivieraDespawnCar()
local okD = pcall(function()
local ev = carDealerRemote("ToggleDespawn")
if ev then ev:InvokeServer() end
end)
if not okD then
rivieraSpawnOnce(rivieraLastSpawnName)
end
pcall(function() Window:Toast({ title = "Despawn", subtitle = "Remote 'ToggleDespawn' nicht gefunden - Spawn-Remote 2x gefeuert", icon = "trash" }) end)
end

local function rivieraRespawnOnDeath()
if not rivieraAutoRespawn then return end
local hum = getHum()
if not hum then return end
if hum.Health > 0 then
rivieraLastHealth = hum.Health
elseif rivieraLastHealth > 0 and hum.Health  0 then hum.Health = hum.MaxHealth
elseif hum.Health  0.25 then
lastHornTime = os.clock()
local horn = v:FindFirstChild("Horn")
if horn and horn:IsA("Sound") then horn:Play() end
end
if vehicleRainbowOn and v then
local hue = (os.clock() * 0.4) % 1
local col = Color3.fromHSV(hue, 0.85, 1)
for _, p in ipairs(v:GetDescendants()) do
if p:IsA("BasePart") and p.Transparency  fall + 25 then lastSafeCFrame = v:GetPivot()
elseif mp.Position.Y <= fall and lastSafeCFrame then
zeroVelocity(v)
pcall(function() v:PivotTo(lastSafeCFrame * CFrame.new(0, 5, 0)) end)
end
end
end
end

local function rivieraTick()
if not rivieraStaminaOn then return end
local now = os.clock()
if now - rivieraLastStamina < 0.1 then return end
rivieraLastStamina = now
pcall(function()
local remotes = RS:FindFirstChild("NX_StaminaRemotes")
local ev = remotes and remotes:FindFirstChild("SetSprinting")
if ev then ev:FireServer(false) end
end)
end

local keyVehicleFling = Enum.KeyCode.G
local keyWalkFling = Enum.KeyCode.H
local keyVehicleNoclip = Enum.KeyCode.N
local keyVehicleFly = Enum.KeyCode.V
local keyPlayerFly = Enum.KeyCode.F
local keyPlayerNoclip = Enum.KeyCode.X
local keyFreecam = Enum.KeyCode.C
local keyVehicleBoost = Enum.KeyCode.LeftShift
local keyVehicleBrake = Enum.KeyCode.LeftControl
local keyVehicleJump = Enum.KeyCode.Space

local function executeUnload()
if unloaded then return end
unloaded = true
workspace.Gravity = originalGravity
restoreNoclipParts()
restorePlayerNoclip()
if waterPlatform then waterPlatform:Destroy() end
pcall(function() Window:Unload() end)
end

local ProtectionTab = Window:CreateTab({ name = "Protection", icon = "shield" })
local FlingTab = Window:CreateTab({ name = "Vehicle Fling", icon = "zap" })
local VehicleTab = Window:CreateTab({ name = "Fahrzeug Mods", icon = "car" })
local PlayerTab = Window:CreateTab({ name = "Spieler FE", icon = "user" })
local RivieraTab = Window:CreateTab({ name = "Italian Riviera", icon = "palmtree" })
local TeleportTab = Window:CreateTab({ name = "Teleport (TP)", icon = "map-pin" })
local SettingsTab = Window:CreateTab({ name = "Settings", icon = "settings" })

local tpTargets = {
"BUSCOMPANY","CARABINIERI BASE","CARDEALERSHIP","CLUB","EMS STATION",
"Foodguy#1","Foodguy#2","Foodguy#3","Foodguy#4","Foodguy#5",
"GASSTATION#1","GASSTATION#2","GASSTATION#3","GUN DEALER#1","GUN DEALER#2",
"GUN DEALER#3","GUN DEALER#4","GUN DEALER#5","GUN DEALER#6",
"HIGHWAY#1","HIGHWAY#10","HIGHWAY#11","HIGHWAY#12","HIGHWAY#13","HIGHWAY#14","HIGHWAY#15","HIGHWAY#16","HIGHWAY#17","HIGHWAY#18","HIGHWAY#19","HIGHWAY#2","HIGHWAY#3","HIGHWAY#4","HIGHWAY#5","HIGHWAY#6","HIGHWAY#7","HIGHWAY#8","HIGHWAY#9",
"LARGO SARAGAT#1","LARGO SARAGAT#2","LARGO SARAGAT#3","LARGO SARAGAT#4","LARGO SARAGAT#5","LARGO SARAGAT#6",
"MECHANIC#1","MECHANIC#2","MILITARY BASE","POLICE STATION","PREFETTURA",
"PROVINCE ROAD#1","PROVINCE ROAD#10","PROVINCE ROAD#11","PROVINCE ROAD#2","PROVINCE ROAD#3","PROVINCE ROAD#4","PROVINCE ROAD#5","PROVINCE ROAD#6","PROVINCE ROAD#7","PROVINCE ROAD#8","PROVINCE ROAD#9","STATE ROAD#1","STATE ROAD#2","STATE ROAD#3","TRUCKCOMPANY",
"VIA COLOMBO#1","VIA COLOMBO#2","VIA COLOMBO#3","VIA COLOMBO#4","VIA DANTE#1","VIA DANTE#2","VIA DEI FIORI#1","VIA DEI FIORI#2","VIA DEI FIORI#3","VIA DEI GIRASOLI#1","VIA DEI GIRASOLI#2","VIA DEI GIRASOLI#3","VIA DEI GIRASOLI#4","VIA DEI GIRASOLI#5","VIA DEI GIRASOLI#6","VIA DEI GIRASOLI#7","VIA DEI GIRASOLI#8","VIA DEI GIRASOLI#9","VIA DELLA CITTA'#1","VIA DELLA CITTA'#2","VIA DELLA CITTA'#3","VIA SANT'ANTONIO#1","VIA SANT'ANTONIO#2","VIA SANT'ANTONIO#3","VIALE DEL PREFETTO#1","VIALE VESPUCCI#1","VIALE VESPUCCI#2","VIALE VESPUCCI#3",
}

local function teleportToGps(name)
local gf = RS:FindFirstChild("NX_GPSPoints")
local t = gf and gf:FindFirstChild(name)
local root = getRoot()
if not t or not root then return end
local pos = t:IsA("BasePart") and t.Position or (t:IsA("Model") and t:GetPivot().Position)
zeroVelocity(getChar())
root.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
end

ProtectionTab:CreateSection({ name = "Anti-Death & Anti-Ragdoll" })
ProtectionTab:CreateToggle({
name = "Anti Death (Health immer max)",
flag = "AntiDeath",
value = false,
callback = function(v) antiDyingOn = v end,
})
ProtectionTab:CreateToggle({
name = "Anti Ragdoll / GettingUp",
flag = "AntiRagdoll",
value = true,
callback = function(v) antiRagdollOn = v end,
})
ProtectionTab:CreateToggle({
name = "Anti Fall Damage",
flag = "AntiFall",
value = true,
callback = function(v) antiFallDamageOn = v end,
})
ProtectionTab:CreateToggle({
name = "Anti Void (Teleport zurück)",
flag = "AntiVoid",
value = true,
callback = function(v) antiVoidOn = v end,
})
ProtectionTab:CreateSection({ name = "Vehicle Schutz" })
ProtectionTab:CreateToggle({
name = "Anti Vehicle Fling",
flag = "AntiFling",
value = true,
callback = function(v) antiFlingOn = v end,
})

FlingTab:CreateSection({ name = "Fling Auslöser" })
FlingTab:CreateButton({
name = "Fahrzeug Fling (G)",
callback = function()
flingModeOn = true
task.spawn(function()
local v = getVehicle()
local mp = v and getMovePart(v)
if not mp then flingModeOn = false return end
for _ = 1, 4 do
mp.AssemblyLinearVelocity = Vector3.new(flingVelocity, flingVelocity, flingVelocity)
task.wait(velocityDuration)
end
totalFlings = totalFlings + 1
flingModeOn = false
end)
end,
})
FlingTab:CreateButton({
name = "Spieler Fling (H)",
callback = function()
local root = getRoot()
if not root then return end
for _ = 1, 4 do
root.AssemblyLinearVelocity = Vector3.new(flingVelocity, flingVelocity, flingVelocity)
task.wait(velocityDuration)
end
end,
})
FlingTab:CreateSlider({
name = "Fling Velocity",
flag = "FlingVelocity",
range = { 100, 5000 }, increment = 50, value = 1600,
callback = function(v) flingVelocity = v end,
})
FlingTab:CreateSlider({
name = "Fling Dauer",
flag = "FlingDuration",
range = { 0.05, 0.5 }, increment = 0.05, value = 0.1,
callback = function(v) velocityDuration = v end,
})

VehicleTab:CreateSection({ name = "Fahrzeug FE" })
VehicleTab:CreateToggle({
name = "Vehicle Noclip (N)",
flag = "VehNoclip",
value = false,
callback = function(v) vehicleNoclipOn = v end,
})
VehicleTab:CreateToggle({
name = "Vehicle Fly (V)",
flag = "VehFly",
value = false,
callback = function(v) vehicleFlyOn = v end,
})
VehicleTab:CreateSlider({
name = "Vehicle Fly Speed",
flag = "VehFlySpeed",
range = { 20, 400 }, increment = 10, value = 90,
callback = function(v) vehicleFlySpeed = v end,
})
VehicleTab:CreateToggle({
name = "Vehicle Boost (LShift)",
flag = "VehBoost",
value = false,
callback = function(v) vehicleBoostOn = v end,
})
VehicleTab:CreateSlider({
name = "Vehicle Boost Speed",
flag = "VehBoostSpeed",
range = { 50, 600 }, increment = 10, value = 150,
callback = function(v) vehicleBoostSpeed = v end,
})
VehicleTab:CreateToggle({
name = "Vehicle Brake (LCtrl)",
flag = "VehBrake",
value = false,
callback = function(v) vehicleBrakeOn = v end,
})
VehicleTab:CreateToggle({
name = "Vehicle Jump (Space)",
flag = "VehJump",
value = false,
callback = function(v) vehicleJumpOn = v end,
})
VehicleTab:CreateSlider({
name = "Jump Power",
flag = "VehJumpPower",
range = { 20, 200 }, increment = 5, value = 65,
callback = function(v) vehicleJumpPower = v end,
})
VehicleTab:CreateSection({ name = "Fahrzeug Effekte" })
VehicleTab:CreateToggle({
name = "Auto Flip (Umdrehen)",
flag = "VehFlip",
value = false,
callback = function(v) autoFlipOn = v end,
})
VehicleTab:CreateToggle({
name = "Vehicle Spin",
flag = "VehSpin",
value = false,
callback = function(v) vehicleSpinOn = v end,
})
VehicleTab:CreateSlider({
name = "Spin Speed",
flag = "VehSpinSpeed",
range = { 5, 100 }, increment = 5, value = 25,
callback = function(v) vehicleSpinSpeed = v end,
})
VehicleTab:CreateToggle({
name = "Rainbow Car",
flag = "VehRainbow",
value = false,
callback = function(v) vehicleRainbowOn = v end,
})
VehicleTab:CreateToggle({
name = "Horn Spam",
flag = "VehHorn",
value = false,
callback = function(v) vehicleHornSpamOn = v end,
})
VehicleTab:CreateSection({ name = "Gravitation" })
VehicleTab:CreateSlider({
name = "Gravity Scale",
flag = "GravityScale",
range = { 0, 2 }, increment = 0.1, value = 1,
callback = function(v)
vehicleGravityScale = v
workspace.Gravity = originalGravity * v
end,
})

PlayerTab:CreateSection({ name = "Spieler Speed" })
PlayerTab:CreateToggle({
name = "Speed Hack",
flag = "PlayerSpeed",
value = false,
callback = function(v)
playerSpeedOn = v
local hum = getHum()
if hum then hum.WalkSpeed = v and playerWalkSpeed or 16 end
end,
})
PlayerTab:CreateSlider({
name = "Walk Speed",
flag = "PlayerWalkSpeed",
range = { 16, 200 }, increment = 2, value = 32,
callback = function(v)
playerWalkSpeed = v
if playerSpeedOn then local hum = getHum() if hum then hum.WalkSpeed = v end end
end,
})
PlayerTab:CreateToggle({
name = "Jump Power Hack",
flag = "PlayerJump",
value = false,
callback = function(v)
playerJumpOn = v
local hum = getHum()
if hum then hum.JumpPower = v and playerJumpPower or 50 end
end,
})
PlayerTab:CreateSlider({
name = "Jump Power",
flag = "PlayerJumpPower",
range = { 50, 300 }, increment = 5, value = 75,
callback = function(v)
playerJumpPower = v
if playerJumpOn then local hum = getHum() if hum then hum.JumpPower = v end end
end,
})
PlayerTab:CreateToggle({
name = "Infinite Jump",
flag = "PlayerInfJump",
value = false,
callback = function(v) playerInfJumpOn = v end,
})
PlayerTab:CreateSection({ name = "Spieler Movement" })
PlayerTab:CreateToggle({
name = "Player Noclip (X)",
flag = "PlayerNoclip",
value = false,
callback = function(v)
playerNoclipOn = v
if not v then restorePlayerNoclip() end
end,
})
PlayerTab:CreateToggle({
name = "Player Fly (F)",
flag = "PlayerFly",
value = false,
callback = function(v) playerFlyOn = v end,
})
PlayerTab:CreateSlider({
name = "Fly Speed",
flag = "PlayerFlySpeed",
range = { 20, 300 }, increment = 10, value = 60,
callback = function(v) playerFlySpeed = v end,
})
PlayerTab:CreateToggle({
name = "Swim in Air",
flag = "PlayerSwimAir",
value = false,
callback = function(v) playerSwimAirOn = v end,
})
PlayerTab:CreateSection({ name = "Spieler Effekte" })
PlayerTab:CreateToggle({
name = "Player Spin",
flag = "PlayerSpin",
value = false,
callback = function(v) playerSpinOn = v end,
})
PlayerTab:CreateSlider({
name = "Spin Speed",
flag = "PlayerSpinSpeed",
range = { 5, 100 }, increment = 5, value = 30,
callback = function(v) playerSpinSpeed = v end,
})

SettingsTab:CreateSection({ name = "Lighting" })
SettingsTab:CreateToggle({
name = "Fullbright",
flag = "Fullbright",
value = false,
callback = function(v)
fullbrightOn = v
if v then
Lighting.Brightness = 3
Lighting.ClockTime = 12
Lighting.GlobalShadows = false
Lighting.Ambient = Color3.fromRGB(180, 180, 180)
else
Lighting.Brightness = origLighting.Brightness
Lighting.ClockTime = origLighting.ClockTime
Lighting.GlobalShadows = origLighting.GlobalShadows
Lighting.Ambient = origLighting.Ambient
end
end,
})
SettingsTab:CreateToggle({
name = "No Fog",
flag = "NoFog",
value = false,
callback = function(v)
noFogOn = v
if v then Lighting.FogEnd = 100000 else Lighting.FogEnd = origLighting.FogEnd end
end,
})
SettingsTab:CreateSection({ name = "Sonstiges" })
SettingsTab:CreateButton({
name = "Respawn (Character)",
callback = function()
local hum = getHum()
if hum then hum.Health = 0 end
end,
})
SettingsTab:CreateButton({
name = "Alle Connections trennen & UI schließen",
callback = function() executeUnload() end,
})

RivieraTab:CreateSection({ name = "Spawn & Respawn" })
RivieraTab:CreateButton({
name = "Torino Koala Urban Spawnen",
callback = function() rivieraSpawnCar("Torino Koala Urban", 1) end,
})
RivieraTab:CreateButton({
name = "Despawnen (Auto weg)",
callback = function() rivieraDespawnCar() end,
})
RivieraTab:CreateButton({
name = "Respawn x2",
callback = function() rivieraSpawnCar(rivieraLastSpawnName, 2) end,
})
RivieraTab:CreateToggle({
name = "Auto-Respawn bei Tod",
flag = "RivAutoRespawn",
value = false,
callback = function(v) rivieraAutoRespawn = v end,
})
RivieraTab:CreateInput({
name = "Eigenes Auto (Name)",
placeholder = "z.B. Torino Koala Urban",
flag = "RivCustomCar",
callback = function(t) if t and t ~= "" then rivieraSpawnCar(t, 1) end end,
})

RivieraTab:CreateSection({ name = "Car Remotes (Node-Toggles)" })
RivieraTab:CreateButton({ name = "Flasher / Lichthupe AN", callback = function() carHeadlights(true) end })
RivieraTab:CreateButton({ name = "Flasher / Lichthupe AUS", callback = function() carHeadlights(false) end })
RivieraTab:CreateButton({ name = "Warnblinker AN", callback = function() carHazards(true) end })
RivieraTab:CreateButton({ name = "Warnblinker AUS", callback = function() carHazards(false) end })
RivieraTab:CreateButton({ name = "Bremslicht AN", callback = function() carBrakeLight(true) end })
RivieraTab:CreateButton({ name = "Bremslicht AUS", callback = function() carBrakeLight(false) end })
RivieraTab:CreateButton({ name = "Hupe spielen", callback = function() carHornSpam() end })
RivieraTab:CreateButton({ name = "Musik abspielen", callback = function() carPlayMusic() end })
RivieraTab:CreateToggle({
name = "Smoke / Auspuff Qualm AN",
flag = "RivSmoke",
value = false,
callback = function(v) carSmoke(v) end,
})

RivieraTab:CreateSection({ name = "Car Mods (Indestructible & Fahrwerk)" })
RivieraTab:CreateToggle({
name = "Indestructible Car",
flag = "RivIndestructible",
value = false,
callback = function(v) indestructibleCarOn = v end,
})
RivieraTab:CreateToggle({
name = "Suspension Lift",
flag = "RivSuspLift",
value = false,
callback = function(v) suspensionLiftOn = v end,
})
RivieraTab:CreateSlider({
name = "Suspension Offset Y",
flag = "RivSuspOffset",
range = { -2, 5 }, increment = 0.1, value = 0,
callback = function(v) suspensionOffsetY = v end,
})
RivieraTab:CreateToggle({
name = "Wheel Scale",
flag = "RivWheelScale",
value = false,
callback = function(v) wheelScaleOn = v end,
})
RivieraTab:CreateSlider({
name = "Wheel Scale Faktor",
flag = "RivWheelFactor",
range = { 0.5, 3 }, increment = 0.1, value = 1.3,
callback = function(v) wheelScaleValue = v end,
})

RivieraTab:CreateSection({ name = "Game Remotes" })
RivieraTab:CreateToggle({
name = "Infinite Stamina",
flag = "RivStamina",
value = false,
callback = function(v) rivieraStaminaOn = v end,
})
RivieraTab:CreateToggle({
name = "NX_ZoneWarn blocken",
flag = "RivBlockZone",
value = true,
callback = function(v) blockZoneWarnOn = v end,
})
RivieraTab:CreateToggle({
name = "NX_FallDamage blocken",
flag = "RivBlockFall",
value = true,
callback = function(v) blockFallDamageOn = v end,
})

RivieraTab:CreateSection({ name = "Notfalls" })
RivieraTab:CreateButton({
name = "Rocket Boost (nach vorn)",
callback = function()
local v = getVehicle()
local mp = v and getMovePart(v)
if mp then mp.AssemblyLinearVelocity = mp.CFrame.LookVector * 400 end
end,
})
RivieraTab:CreateButton({
name = "Auto vor mir spawnen (Bring)",
callback = function()
local v = getVehicle()
local r = getRoot()
if not v or not r then return end
zeroVelocity(getChar())
if getHum() then getHum().Sit = false end
task.wait(0.1)
v:PivotTo(CFrame.new(r.CFrame.Position + r.CFrame.LookVector * 8 + Vector3.new(0, 2, 0)))
end,
})

table.insert(mainConnections, RunService.Heartbeat:Connect(function(dt)
if unloaded then return end
protectionTick()
vehicleNoclipTick()
suspensionTick()
wheelScaleTick()
indestructibleTick()
vehicleExtrasTick()
rivieraTick()
rivieraRespawnOnDeath()
if playerSpeedOn then local h = getHum() if h then h.WalkSpeed = playerWalkSpeed end end
if playerJumpOn then local h = getHum() if h then h.JumpPower = playerJumpPower end end
if playerNoclipOn then
local ch = getChar()
if ch then
for _, p in ipairs(ch:GetDescendants()) do
if p:IsA("BasePart") then
if playerNoclipCache[p] == nil then playerNoclipCache[p] = p.CanCollide end
p.CanCollide = false
end
end
end
end
if playerSpinOn then
local r = getRoot()
if r then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(playerSpinSpeed * dt), 0) end
end
end))

table.insert(mainConnections, UserInputService.JumpRequest:Connect(function()
if playerInfJumpOn then
local hum = getHum()
if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end
end))

table.insert(mainConnections, RunService.RenderStepped:Connect(function(dt)
if playerFlyOn then
local root, cam = getRoot(), workspace.CurrentCamera
if not root or not cam then return end
local move = Vector3.zero
if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.yAxis end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.yAxis end
root.AssemblyLinearVelocity = move * playerFlySpeed
end
if vehicleFlyOn then
local v = getVehicle()
if v then
local mp = getMovePart(v)
local cam = workspace.CurrentCamera
if mp and cam then
local move = Vector3.zero
if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.yAxis end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.yAxis end
mp.AssemblyLinearVelocity = move * vehicleFlySpeed
end
end
end
if vehicleBoostOn and UserInputService:IsKeyDown(keyVehicleBoost) then
local v = getVehicle()
local mp = v and getMovePart(v)
if mp then mp.AssemblyLinearVelocity = mp.CFrame.LookVector * vehicleBoostSpeed end
end
if vehicleBrakeOn and UserInputService:IsKeyDown(keyVehicleBrake) then
local v = getVehicle()
if v then zeroVelocity(v) end
end
if vehicleJumpOn and UserInputService:IsKeyDown(keyVehicleJump) then
local v = getVehicle()
local mp = v and getMovePart(v)
if mp then mp.AssemblyLinearVelocity = Vector3.new(mp.AssemblyLinearVelocity.X, vehicleJumpPower, mp.AssemblyLinearVelocity.Z) end
end
if vehicleSpinOn then
local v = getVehicle()
local mp = v and getMovePart(v)
if mp then mp.AssemblyAngularVelocity = Vector3.new(0, math.rad(vehicleSpinSpeed), 0) end
end
if autoFlipOn then
local v = getVehicle()
local mp = v and getMovePart(v)
if mp then
local up = mp.CFrame.UpVector
if up.Y < 0.5 then mp.CFrame = CFrame.new(mp.Position) end
end
end
end))

pcall(function()
Window:Toast({ title = "Suite v3.1 Geladen", subtitle = "Alle Tabs aktiv | Riviera Master", icon = "sparkles" })
end)
end)

if not ok then warn("[Suite v3.1] " .. tostring(err)) end

baue im längeren script die funktionen als full script udn ohne -- notizen vond emm kleineren ein danke udn shcick es als full script mit halt dann 2.8