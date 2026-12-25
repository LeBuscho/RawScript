ich weiß jetzt die probelme mach das hier walk fling anbleibt und nd bei jedem ziel wieder aus geht danke also bei fling all un immer full script ohne -- notizen auch dn -- ===== und baue ein indestuctable car udn car mods mit so sliders wie bei vortex hier der script denk dran es ist rayfieldd gen2 bei syntax problemem oder fragen guck bei https://docs.sirius.menu/rayfield-gen2 und hier der script mach es dann 2.8.2 local ok, err = pcall(function()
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
subtitle = "v2.8 PREMIUM & Riviera | Gen2",
theme = "amethyst",
sidebarLayout = true,
configuration = {
autoSave = true,
autoLoad = true,
fileName = "UniversalFEVehicleSuite_premium_v28",
},
})

task.wait(0.5)
pcall(function()
Window:CreateTag({
text = "v2.8 PREMIUM",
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
if math.abs(size.Y - size.Z) < 0.25 or math.abs(size.X - size.Y) < 0.25 then
return true
end
end
end
end
return false
end

local flingModeOn = false
local flingVelocity = 1600
local velocityDuration = 0.1
local autoReenterOn = true
local minTargetSpeed = 5
local flingTargetMode = "Alle"
local totalFlings = 0

local antiFlingOn = true
local antiFallDamageOn = true
local antiDyingOn = false
local antiRagdollOn = true
local antiVoidOn = true

local vehicleNoclipOn = false
local vehicleBoostOn = false
local vehicleBoostSpeed = 150
local vehicleBrakeOn = false
local vehicleJumpOn = false
local vehicleJumpPower = 65
local vehicleFlyOn = false
local vehicleFlySpeed = 90
local autoFlipOn = false
local vehicleSpinOn = false
local vehicleSpinSpeed = 25
local vehicleGravityScale = 1
local vehicleRainbowOn = false
local vehicleWaterDriveOn = false
local vehicleDriftOn = false
local vehicleHornSpamOn = false
local vehicleFreezeOn = false

local passengerDriveOn = false
local passengerOriginalSeat = nil

local seatKickProtectOn = false
local seatKickTrackedVehicle = nil
local seatKickTrackedSeat = nil
local seatKickReclaiming = false
local seatKickLastHeartbeat = 0

local walkFlingOn = false
local walkFlingPower = 20000

local playerSpeedOn = false
local playerWalkSpeed = 32
local playerJumpOn = false
local playerJumpPower = 75
local playerInfJumpOn = false
local playerNoclipOn = false
local playerFlyOn = false
local playerFlySpeed = 60
local playerSpinOn = false
local playerSpinSpeed = 30
local playerSwimAirOn = false
local playerFlingAuraOn = false
local playerFlingAuraRange = 12
local playerClickTpOn = false
local playerOrbitTarget = ""
local playerOrbitOn = false
local playerOrbitSpeed = 4
local playerOrbitDist = 6

local moonGravityOn = false
local originalGravity = workspace.Gravity
local cameraSpinOn = false
local cameraSpinSpeed = 30
local cameraSpinAngle = 0
local autoClickerOn = false
local autoClickerCPS = 10
local playerTrailOn = false
local trailObject = nil
local selfGlowOn = false
local glowHighlight = nil
local ultraZoomOn = false
local ultraZoomValue = 500
local originalZoom = 128
local savedPosition = nil

local rivieraStaminaOn = false
local rivieraLastStamina = 0
local rivieraSpawnCount = 0
local rivieraAutoRespawn = false

local blockZoneWarnOn = true
local blockFallDamageOn = true

local playerEspOn = false
local vehicleEspOn = false
local espMaxDistance = 3000
local playerEspColor = Color3.fromRGB(168, 110, 246)
local vehicleEspColor = Color3.fromRGB(80, 220, 255)

local fullbrightOn = false
local noFogOn = false
local customFovOn = false
local customFovValue = 90
local freecamOn = false
local freecamSpeed = 60

local antiAfkOn = true
local autoPromptOn = false
local chatSpamOn = false
local chatSpamText = "FE Suite v2.8"
local chatSpamDelay = 3

local flingAllLoopTime = 2
local flingAllAntiSit = true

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

local state = "idle"
local velocityStartTime = 0
local flingVehicle = nil
local flingSeat = nil
local savedVehicleCFrame = nil
local lastSafeCFrame = nil
local touchConns = {}
local touchConnsVehicle = nil
local noclipOriginalCollide = {}
local playerNoclipCache = {}
local antiFlingCache = {}
local originalVehicleColors = {}
local frozenVehicleParts = {}
local waterPlatform = nil
local orbitAngle = 0
local freecamPos = Vector3.zero
local freecamRot = Vector2.zero
local lastAutoClick = 0

local origLighting = {
Brightness = Lighting.Brightness,
ClockTime = Lighting.ClockTime,
FogEnd = Lighting.FogEnd,
GlobalShadows = Lighting.GlobalShadows,
Ambient = Lighting.Ambient,
}

local mainConnections = {}
local unloaded = false

local guiParent = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
local oldEsp = guiParent:FindFirstChild("SuiteESP_Gen2_v28")
if oldEsp then pcall(function() oldEsp:Destroy() end) end
local espFolder = Instance.new("Folder")
espFolder.Name = "SuiteESP_Gen2_v28"
espFolder.Parent = guiParent

local function disconnectTouchConns()
for _, conn in ipairs(touchConns) do
pcall(function() conn:Disconnect() end)
end
touchConns = {}
touchConnsVehicle = nil
end

local function resolveTarget(hit, ignoreVehicle)
if not hit or not hit:IsA("BasePart") or hit.Anchored then return false end
local myChar = getChar()
if myChar and (hit == myChar or hit:IsDescendantOf(myChar)) then return false end
if ignoreVehicle and hit:IsDescendantOf(ignoreVehicle) then return false end
local model = hit:FindFirstAncestorOfClass("Model")
if not model or model == myChar or model == ignoreVehicle then return false end
local isPlayer = Players:GetPlayerFromCharacter(model) ~= nil
local isNPC = not isPlayer and model:FindFirstChildOfClass("Humanoid") ~= nil
if flingTargetMode == "Nur Spieler" then return isPlayer end
if flingTargetMode == "Spieler & NPCs" then return isPlayer or isNPC end
if flingTargetMode == "Nur Fahrzeuge" then
if isPlayer or isNPC then return false end
local movePart = getMovePart(model)
return movePart and movePart.AssemblyLinearVelocity.Magnitude >= minTargetSpeed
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
if hum.Health < hum.MaxHealth and hum.Health > 0 then
hum.Health = hum.MaxHealth
elseif hum.Health <= 0 then
hum.Health = hum.MaxHealth or 100
end
elseif hum then
pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end)
end
if antiRagdollOn and hum then
pcall(function()
hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
end)
local st = hum:GetState()
if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll then
hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end
end
if antiFallDamageOn and root and hum and not hum.Sit and not playerFlyOn then
local vel = root.AssemblyLinearVelocity
if vel.Y < -55 then
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.FilterDescendantsInstances = { char }
local hit = workspace:Raycast(root.Position, Vector3.new(0, -18, 0), rayParams)
if hit then
root.AssemblyLinearVelocity = Vector3.new(vel.X, -10, vel.Z)
hum:ChangeState(Enum.HumanoidStateType.Landed)
end
end
end
if antiFlingOn then
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
local isThreat = false
if tRoot then
if tRoot.AssemblyAngularVelocity.Magnitude > 35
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
elseif movePart.Position.Y <= fallHeight and lastSafeCFrame then
zeroVelocity(vehicle)
pcall(function() vehicle:PivotTo(lastSafeCFrame * CFrame.new(0, 5, 0)) end)
end
end
elseif root then
if root.Position.Y > fallHeight + 25 then
lastSafeCFrame = root.CFrame
elseif root.Position.Y <= fallHeight and lastSafeCFrame then
zeroVelocity(getChar())
pcall(function() root.CFrame = lastSafeCFrame * CFrame.new(0, 5, 0) end)
end
end
end
if not vehicle then
if next(originalVehicleColors) ~= nil then
restoreVehicleColors()
end
if waterPlatform then
waterPlatform:Destroy()
waterPlatform = nil
end
return
end
local movePart = getMovePart(vehicle)
if not movePart then return end
if vehicleRainbowOn then
local hue = (os.clock() * 0.4) % 1
local col = Color3.fromHSV(hue, 0.85, 1)
for _, part in ipairs(vehicle:GetDescendants()) do
if part:IsA("BasePart") and part.Transparency < 1 then
if originalVehicleColors[part] == nil then
originalVehicleColors[part] = part.Color
end
part.Color = col
end
end
elseif next(originalVehicleColors) ~= nil then
restoreVehicleColors()
end
if vehicleWaterDriveOn then
if not waterPlatform or not waterPlatform.Parent then
waterPlatform = Instance.new("Part")
waterPlatform.Name = "FEWaterDrivePad"
waterPlatform.Size = Vector3.new(45, 1, 45)
waterPlatform.Anchored = true
waterPlatform.CanCollide = true
waterPlatform.Transparency = 0.75
waterPlatform.Color = Color3.fromRGB(80, 220, 255)
waterPlatform.Material = Enum.Material.Neon
waterPlatform.Parent = workspace
end
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.FilterDescendantsInstances = { vehicle, getChar(), waterPlatform }
local res = workspace:Raycast(movePart.Position + Vector3.new(0, 5, 0), Vector3.new(0, -30, 0), rayParams)
if res and res.Material == Enum.Material.Water then
waterPlatform.Position = Vector3.new(movePart.Position.X, res.Position.Y, movePart.Position.Z)
else
waterPlatform.Position = Vector3.new(0, -50000, 0)
end
elseif waterPlatform then
waterPlatform:Destroy()
waterPlatform = nil
end
if vehicleHornSpamOn and os.clock() - lastHornTime > 0.25 then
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
if upVector.Y < 0.25 and movePart.AssemblyLinearVelocity.Magnitude < 15 then
local pos = vehicle:GetPivot().Position
local look = movePart.CFrame.LookVector
local flatLook = Vector3.new(look.X, 0, look.Z)
if flatLook.Magnitude < 0.05 then
flatLook = Vector3.new(0, 0, -1)
end
zeroVelocity(vehicle)
vehicle:PivotTo(CFrame.lookAt(pos + Vector3.new(0, 3, 0), pos + Vector3.new(0, 3, 0) + flatLook.Unit))
end
end
if vehicleBoostOn and isKeyHeld(keyVehicleBoost) and state == "idle" then
local look = movePart.CFrame.LookVector
local currentY = movePart.AssemblyLinearVelocity.Y
movePart.AssemblyLinearVelocity = Vector3.new(look.X * vehicleBoostSpeed, currentY, look.Z * vehicleBoostSpeed)
end
if vehicleBrakeOn and isKeyHeld(keyVehicleBrake) and state == "idle" then
zeroVelocity(vehicle)
end
end

local function passengerDriveTick()
if not passengerDriveOn then return end
local hum = getHum()
local vehicle = getVehicle()
if not hum or not vehicle then return end
local driverSeat = getDriverSeat(vehicle)
if not driverSeat then return end
local seat = getSeat()
if seat == driverSeat then
if passengerOriginalSeat and passengerOriginalSeat.Parent then
local char = getChar()
if char then
pcall(function()
char:PivotTo(passengerOriginalSeat.CFrame * CFrame.new(0, 0.2, 0))
end)
end
end
return
end
if seat and seat:IsA("Seat") then
passengerOriginalSeat = seat
end
pcall(function() driverSeat:Sit(hum) end)
end

local function disablePassengerDrive()
passengerDriveOn = false
local hum = getHum()
if hum and passengerOriginalSeat and passengerOriginalSeat.Parent then
pcall(function() passengerOriginalSeat:Sit(hum) end)
end
passengerOriginalSeat = nil
end

local function seatKickReclaimLoop()
seatKickReclaiming = true
local attempts = 0
while seatKickProtectOn and attempts < 30 do
attempts += 1
local hum = getHum()
local char = getChar()
local root = getRoot()
if not hum or not char or not root or hum.Health <= 0 then
seatKickReclaiming = false
return
end
local targetSeat = seatKickTrackedSeat
if not targetSeat or not targetSeat.Parent or not targetSeat:IsA("VehicleSeat") then
seatKickReclaiming = false
return
end
local seat = getSeat()
if seat == targetSeat then
seatKickReclaiming = false
return
end
local vehicle = seatKickTrackedVehicle
if vehicle and vehicle.Parent and targetSeat.Occupant == nil then
local seatCFrame = targetSeat.CFrame
pcall(function()
hum.Sit = false
hum:ChangeState(Enum.HumanoidStateType.Jumping)
root.CFrame = seatCFrame * CFrame.new(0, 0.3, 0)
local vMove = getMovePart(vehicle)
root.AssemblyLinearVelocity = vMove and vMove.AssemblyLinearVelocity or Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
end)
task.wait(0.05)
local hum2 = getHum()
if hum2 and targetSeat.Parent and targetSeat.Occupant == nil then
pcall(function() targetSeat:Sit(hum2) end)
end
task.wait(0.05)
local checkSeat = getSeat()
if checkSeat == targetSeat then
seatKickReclaiming = false
return
end
else
if not vehicle or not vehicle.Parent then
seatKickTrackedVehicle = nil
seatKickTrackedSeat = nil
seatKickReclaiming = false
return
end
task.wait(0.1)
end
end
seatKickReclaiming = false
end

local function seatKickProtectTick()
if not seatKickProtectOn then
seatKickTrackedVehicle = nil
seatKickTrackedSeat = nil
return
end
local hum = getHum()
if not hum or hum.Health <= 0 then return end
local now = os.clock()
local seat = getSeat()
if seat then
if seat:IsA("VehicleSeat") then
local vehicle = getVehicle()
if vehicle and vehicle ~= seatKickTrackedVehicle then
seatKickTrackedVehicle = vehicle
seatKickTrackedSeat = seat
elseif vehicle == seatKickTrackedVehicle and seat ~= seatKickTrackedSeat then
seatKickTrackedSeat = seat
end
end
return
end
if now - seatKickLastHeartbeat < 0.15 then return end
seatKickLastHeartbeat = now
if not seatKickReclaiming and seatKickTrackedSeat and seatKickTrackedSeat.Parent then
task.spawn(seatKickReclaimLoop)
end
end

local function disableSeatKickProtect()
seatKickProtectOn = false
seatKickTrackedVehicle = nil
seatKickTrackedSeat = nil
seatKickReclaiming = false
end

local function funExtrasTick(dt)
if moonGravityOn then
workspace.Gravity = 45
elseif workspace.Gravity == 45 then
workspace.Gravity = originalGravity
end
if cameraSpinOn then
local cam = workspace.CurrentCamera
if cam and cam.CameraType ~= Enum.CameraType.Scriptable then
cameraSpinAngle += dt * cameraSpinSpeed
cam.CFrame = CFrame.new(cam.CFrame.Position) * CFrame.Angles(0, math.rad(cameraSpinAngle), 0)
end
end
if autoClickerOn and os.clock() - lastAutoClick >= (1 / autoClickerCPS) then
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
if now - rivieraLastStamina < 0.1 then return end
rivieraLastStamina = now
pcall(function()
local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("NX_StaminaRemotes")
local ev = remotes and remotes:FindFirstChild("SetSprinting")
if ev then
ev:FireServer(false)
end
end)
end

local function rivieraSpawnCar(carName)
rivieraSpawnCount = 0
task.spawn(function()
for i = 1, 2 do
local okSpawn, spawnErr = pcall(function()
local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("NX_CarDealerRemotes")
local ev = remotes and remotes:FindFirstChild("ToggleSpawn")
if ev then
ev:InvokeServer(carName)
end
end)
if okSpawn then
rivieraSpawnCount += 1
pcall(function()
Window:Toast({
title = "Italian Riviera",
subtitle = carName .. " wird gespawnt (" .. i .. "/2)...",
icon = "car",
})
end)
else
pcall(function()
Window:Toast({
title = "Italian Riviera",
subtitle = "Spawn fehlgeschlagen: " .. tostring(spawnErr),
icon = "triangle-alert",
})
end)
end
task.wait(0.2)
end
if rivieraAutoRespawn then
pcall(function()
Window:Toast({
title = "Italian Riviera",
subtitle = "Auto-Respawn aktiv - feuer erneut...",
icon = "refresh-cw",
})
end)
task.wait(0.4)
rivieraSpawnCar(carName)
end
end)
end

local function enableTrail()
local root = getRoot()
if root and not trailObject then
pcall(function()
trailObject = Instance.new("Trail")
local a0 = Instance.new("Attachment")
local a1 = Instance.new("Attachment")
a0.Position = Vector3.new(0, 1, 0)
a1.Position = Vector3.new(0, -1, 0)
a0.Parent = root
a1.Parent = root
trailObject.Attachment0 = a0
trailObject.Attachment1 = a1
trailObject.Lifetime = 1.2
trailObject.Color = ColorSequence.new(Color3.fromRGB(168, 110, 246), Color3.fromRGB(80, 220, 255))
trailObject.Transparency = NumberSequence.new(0.2, 1)
trailObject.LightEmission = 1
trailObject.Parent = root
trailObject:SetAttribute("A0", true)
end)
end
end

local function disableTrail()
if trailObject then
pcall(function()
local a0 = trailObject.Attachment0
local a1 = trailObject.Attachment1
trailObject:Destroy()
if a0 then a0:Destroy() end
if a1 then a1:Destroy() end
end)
trailObject = nil
end
end

local function findPlayerByPartialName(query)
if not query or query == "" then return nil end
local q = string.lower(query)
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
if string.find(string.lower(plr.Name), q, 1, true)
or string.find(string.lower(plr.DisplayName), q, 1, true) then
return plr
end
end
end
return nil
end

local function playerTick(dt)
local char = getChar()
local root = getRoot()
local hum = getHum()
if not char or not root or not hum then return end
if playerNoclipOn then
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
if playerNoclipCache[part] == nil then
playerNoclipCache[part] = part.CanCollide
end
part.CanCollide = false
end
end
elseif next(playerNoclipCache) ~= nil then
restorePlayerNoclip()
end
if playerSwimAirOn then
hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, true)
hum:ChangeState(Enum.HumanoidStateType.Swimming)
end
if not hum.Sit then
if playerSpeedOn then hum.WalkSpeed = playerWalkSpeed end
if playerJumpOn then
hum.UseJumpPower = true
hum.JumpPower = playerJumpPower
end
end
if playerFlyOn and not hum.Sit then
local cam = workspace.CurrentCamera
local moveDir = Vector3.zero
if cam then
local look = cam.CFrame.LookVector
local right = cam.CFrame.RightVector
if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += look end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= look end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += right end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= right end
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0, 1, 0) end
end
root.AssemblyLinearVelocity = moveDir.Magnitude > 0 and (moveDir.Unit * playerFlySpeed) or Vector3.new(0, 0.2, 0)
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
if tRoot and (tRoot.Position - root.Position).Magnitude <= playerFlingAuraRange then
autoAuraActive = true
break
end
end
end
end
if (walkFlingOn or autoAuraActive) and not hum.Sit then
local oldVel = root.AssemblyLinearVelocity
root.AssemblyAngularVelocity = Vector3.new(0, walkFlingPower, 0)
root.AssemblyLinearVelocity = oldVel * 1.05 + Vector3.new(0, 0.1, 0)
RunService.RenderStepped:Wait()
if root and root.Parent then
root.AssemblyLinearVelocity = oldVel
root.AssemblyAngularVelocity = Vector3.zero
end
end
end

local function clearESPByTag(tag)
for _, child in ipairs(espFolder:GetChildren()) do
if child:GetAttribute("Tag") == tag then
child:Destroy()
end
end
end

local function getOrCreateESPObject(adornee, tag, fillColor, text)
local key = tag .. "_" .. tostring(adornee:GetDebugId())
local holder = espFolder:FindFirstChild(key)
if not holder then
holder = Instance.new("Folder")
holder.Name = key
holder:SetAttribute("Tag", tag)
holder.Parent = espFolder
local hl = Instance.new("Highlight")
hl.Name = "HL"
hl.Adornee = adornee
hl.FillColor = fillColor
hl.OutlineColor = Color3.new(1, 1, 1)
hl.FillTransparency = 0.55
hl.OutlineTransparency = 0.1
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.Parent = holder
local bb = Instance.new("BillboardGui")
bb.Name = "BB"
bb.Adornee = adornee
bb.Size = UDim2.fromOffset(200, 38)
bb.StudsOffset = Vector3.new(0, 3.8, 0)
bb.AlwaysOnTop = true
bb.Parent = holder
local lbl = Instance.new("TextLabel")
lbl.Name = "Lbl"
lbl.Size = UDim2.fromScale(1, 1)
lbl.BackgroundTransparency = 1
lbl.TextColor3 = fillColor
lbl.TextStrokeTransparency = 0.25
lbl.TextSize = 13
lbl.Font = Enum.Font.GothamBold
lbl.Parent = bb
end
local hl = holder:FindFirstChild("HL")
if hl then hl.FillColor = fillColor end
local bb = holder:FindFirstChild("BB")
if bb and bb:FindFirstChild("Lbl") then
bb.Lbl.Text = text
bb.Lbl.TextColor3 = fillColor
end
return holder
end

local lastEspUpdate = 0
local function updateESPTick()
local now = os.clock()
if now - lastEspUpdate < 0.25 then return end
lastEspUpdate = now
local myRoot = getRoot()
local myChar = getChar()
local myVehicle = getVehicle()
if not playerEspOn then
clearESPByTag("Player")
else
local validKeys = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character and plr.Character.Parent then
local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
local tHum = plr.Character:FindFirstChildOfClass("Humanoid")
if tRoot and tHum and tHum.Health > 0 then
local dist = myRoot and math.floor((tRoot.Position - myRoot.Position).Magnitude) or 0
if dist <= espMaxDistance then
local hp = math.floor(tHum.Health)
local info = string.format("%s [%d HP] [%dm]", plr.DisplayName, hp, dist)
local h = getOrCreateESPObject(plr.Character, "Player", playerEspColor, info)
validKeys[h.Name] = true
end
end
end
end
for _, child in ipairs(espFolder:GetChildren()) do
if child:GetAttribute("Tag") == "Player" and not validKeys[child.Name] then
child:Destroy()
end
end
end
if not vehicleEspOn then
clearESPByTag("Vehicle")
else
local validKeys = {}
local seenModels = {}
for _, desc in ipairs(workspace:GetDescendants()) do
if desc:IsA("VehicleSeat") then
local model = desc:FindFirstAncestorOfClass("Model")
if model and model ~= myVehicle and model ~= myChar and not seenModels[model] then
seenModels[model] = true
local movePart = getMovePart(model)
if movePart then
local dist = myRoot and math.floor((movePart.Position - myRoot.Position).Magnitude) or 0
if dist <= espMaxDistance then
local driverName = "Leer"
if desc.Occupant then
local dChar = desc.Occupant.Parent
local dPlr = dChar and Players:GetPlayerFromCharacter(dChar)
driverName = dPlr and dPlr.DisplayName or dChar.Name
end
local info = string.format("%s (%s) [%dm]", model.Name, driverName, dist)
local h = getOrCreateESPObject(model, "Vehicle", vehicleEspColor, info)
validKeys[h.Name] = true
end
end
end
end
end
for _, child in ipairs(espFolder:GetChildren()) do
if child:GetAttribute("Tag") == "Vehicle" and not validKeys[child.Name] then
child:Destroy()
end
end
end
end

local function visualAndWorldTick(dt)
local cam = workspace.CurrentCamera
if fullbrightOn then
Lighting.Brightness = 2
Lighting.ClockTime = 14
Lighting.GlobalShadows = false
Lighting.Ambient = Color3.fromRGB(180, 180, 180)
end
if noFogOn then
Lighting.FogEnd = 100000
end
if customFovOn and cam then
cam.FieldOfView = customFovValue
end
if freecamOn and cam then
cam.CameraType = Enum.CameraType.Scriptable
local moveVec = Vector3.zero
if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec += cam.CFrame.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec -= cam.CFrame.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec += cam.CFrame.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec -= cam.CFrame.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.E) then moveVec += Vector3.new(0, 1, 0) end
if UserInputService:IsKeyDown(Enum.KeyCode.Q) then moveVec -= Vector3.new(0, 1, 0) end
local delta = UserInputService:GetMouseDelta()
if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
freecamRot = Vector2.new(
math.clamp(freecamRot.X - delta.Y * 0.005, -1.5, 1.5),
freecamRot.Y - delta.X * 0.005
)
end
local rotCFrame = CFrame.Angles(0, freecamRot.Y, 0) * CFrame.Angles(freecamRot.X, 0, 0)
if moveVec.Magnitude > 0 then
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
if parentPart and (parentPart.Position - root.Position).Magnitude <= desc.MaxActivationDistance + 5 then
pcall(function() fireproximityprompt(desc) end)
end
end
end
end
end
if chatSpamOn and now - lastChatTime >= chatSpamDelay then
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
flingAllRunning = false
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
hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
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
if not bestDist or d < bestDist then
bestSeat, bestDist = desc, d
end
end
end
if bestSeat then
getChar():PivotTo(bestSeat.CFrame * CFrame.new(0, 2, 0))
task.wait(0.1)
pcall(function() bestSeat:Sit(hum) end)
end
end,
})

PlayerTab:CreateSection({ name = "Walkfling & Aura" })
local walkToggle = PlayerTab:CreateToggle({
name = "Walkfling",
description = "Schleudert andere Spieler bei Berührung weg.",
flag = "WalkFling",
value = false,
callback = function(value)
walkFlingOn = value
if not value then zeroVelocity(getChar()) end
end,
})
PlayerTab:CreateToggle({
name = "Auto Fling Aura",
description = "Aktiviert Walkfling automatisch, sobald jemand in deiner Nähe ist.",
flag = "PlayerFlingAura",
value = false,
callback = function(value)
playerFlingAuraOn = value
end,
})
PlayerTab:CreateSlider({
name = "Fling Aura Reichweite",
flag = "FlingAuraRange",
range = { 4, 35 },
increment = 1,
value = 12,
callback = function(value)
playerFlingAuraRange = value
end,
})
PlayerTab:CreateSlider({
name = "Walkfling Stärke",
flag = "WalkFlingPower",
range = { 5000, 75000 },
increment = 1000,
value = 20000,
callback = function(value)
walkFlingPower = value
end,
})

PlayerTab:CreateSection({ name = "Fling All" })
local flingAllRunning = false
PlayerTab:CreateSlider({
name = "Fling All Loop-Dauer (Sek)",
flag = "FlingAllLoopTime",
range = { 1, 10 },
increment = 1,
value = 2,
callback = function(value)
flingAllLoopTime = value
end,
})
PlayerTab:CreateToggle({
name = "Fling All Anti-Sit",
description = "Während des Loop-TPs wird Sitzen komplett blockiert (Seat-State deaktiviert).",
flag = "FlingAllAntiSit",
value = true,
callback = function(value)
flingAllAntiSit = value
end,
})
PlayerTab:CreateButton({
name = "Fling All (Exakte CFrame Loop-TP + Anti-Sit)",
callback = function()
    if flingAllRunning then return end
    flingAllRunning = true
    task.spawn(function()
        local players = Players:GetPlayers()
        for _, plr in ipairs(players) do
            if not flingAllRunning or unloaded then break end
            if plr == LocalPlayer or not plr.Character then continue end
            local targetRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            if not targetRoot then continue end
            local root = getRoot()
            local hum = getHum()
            if not root or not hum then continue end
            -- Anti-Sit: Seat/Seated-State blockieren
            if flingAllAntiSit then
                pcall(function()
                    hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                    hum.Sit = false
                end)
            end
            local endTime = os.clock() + flingAllLoopTime
            -- Exakte CFrame Loop-TP für die eingestellte Dauer
            while flingAllRunning and not unloaded and os.clock() < endTime do
                local tChar = plr.Character
                local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
                if not tRoot then break end
                pcall(function()
                    if flingAllAntiSit then hum.Sit = false end
                    root.CFrame = tRoot.CFrame
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end)
                RunService.RenderStepped:Wait()
            end
            walkFlingOn = true
            task.wait(0.4)
            walkFlingOn = false
            if flingAllAntiSit then
                pcall(function()
                    hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                end)
            end
            zeroVelocity(getChar())
            task.wait(0.2)
        end
        local hum2 = getHum()
        if hum2 and flingAllAntiSit then
            pcall(function() hum2:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end)
        end
        walkFlingOn = false
        zeroVelocity(getChar())
        flingAllRunning = false
        pcall(function()
            Window:Toast({ title = "Fling All v2.8", subtitle = "Fertig", icon = "zap" })
        end)
    end)
end,
})
PlayerTab:CreateButton({
name = "Fling All Stoppen",
callback = function()
    flingAllRunning = false
    walkFlingOn = false
    local hum = getHum()
    if hum then
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end)
    end
    zeroVelocity(getChar())
end,
})

PlayerTab:CreateSection({ name = "FE Bewegung & Physik" })
local playerFlyToggle = PlayerTab:CreateToggle({
name = "Player Fly (WASD + Space/Ctrl)",
flag = "PlayerFly",
value = false,
callback = function(value)
playerFlyOn = value
if not value and getRoot() then
getRoot().AssemblyLinearVelocity = Vector3.zero
end
end,
})
PlayerTab:CreateSlider({
name = "Player Fly Speed",
flag = "PlayerFlySpeed",
range = { 16, 250 },
increment = 4,
value = 60,
callback = function(value)
playerFlySpeed = value
end,
})
local playerNoclipToggle = PlayerTab:CreateToggle({
name = "Player Noclip",
flag = "PlayerNoclip",
value = false,
callback = function(value)
playerNoclipOn = value
if not value then restorePlayerNoclip() end
end,
})
PlayerTab:CreateToggle({
name = "Custom WalkSpeed",
flag = "PlayerSpeedOn",
value = false,
callback = function(value)
playerSpeedOn = value
if not value and getHum() then getHum().WalkSpeed = 16 end
end,
})
PlayerTab:CreateSlider({
name = "WalkSpeed Wert",
flag = "PlayerWalkSpeed",
range = { 16, 200 },
increment = 2,
value = 32,
callback = function(value)
playerWalkSpeed = value
end,
})
PlayerTab:CreateToggle({
name = "Custom JumpPower",
flag = "PlayerJumpOn",
value = false,
callback = function(value)
playerJumpOn = value
if not value and getHum() then getHum().JumpPower = 50 end
end,
})
PlayerTab:CreateSlider({
name = "JumpPower Wert",
flag = "PlayerJumpPower",
range = { 50, 300 },
increment = 5,
value = 75,
callback = function(value)
playerJumpPower = value
end,
})
PlayerTab:CreateToggle({
name = "Infinite Jump",
flag = "PlayerInfJump",
value = false,
callback = function(value)
playerInfJumpOn = value
end,
})
PlayerTab:CreateToggle({
name = "Air Swim (In der Luft schwimmen)",
flag = "PlayerAirSwim",
value = false,
callback = function(value)
playerSwimAirOn = value
end,
})
PlayerTab:CreateToggle({
name = "Player Spinbot",
flag = "PlayerSpin",
value = false,
callback = function(value)
playerSpinOn = value
end,
})
PlayerTab:CreateToggle({
name = "Strg + Klick Teleport (Click TP)",
flag = "PlayerClickTP",
value = false,
callback = function(value)
playerClickTpOn = value
end,
})

PlayerTab:CreateSection({ name = "Spieler Interaktion & Orbit" })
PlayerTab:CreateInput({
name = "Ziel-Spieler (Name)",
placeholder = "Name eingeben...",
flag = "OrbitTargetName",
callback = function(text)
playerOrbitTarget = text
end,
})
PlayerTab:CreateToggle({
name = "Spieler umkreisen (Orbit)",
flag = "PlayerOrbitOn",
value = false,
callback = function(value)
playerOrbitOn = value
end,
})
PlayerTab:CreateButton({
name = "Zu Ziel-Spieler teleportieren",
callback = function()
local targetPlr = findPlayerByPartialName(playerOrbitTarget)
local targetRoot = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
local root = getRoot()
if targetRoot and root then
root.CFrame = targetRoot.CFrame * CFrame.new(0, 2, 3)
end
end,
})
PlayerTab:CreateButton({
name = "Alle Tools aus Backpack ausrüsten",
callback = function()
local char = getChar()
local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
if char and bp then
for _, tool in ipairs(bp:GetChildren()) do
if tool:IsA("Tool") then
tool.Parent = char
end
end
end
end,
})
PlayerTab:CreateButton({
name = "Charakter Respawn (Reset)",
callback = function()
local hum = getHum()
if hum then
hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
hum.Health = 0
end
end,
})

ESPTab:CreateSection({ name = "ESP Einstellungen" })
ESPTab:CreateToggle({
name = "Player ESP (Name, HP & Distanz)",
flag = "PlayerESP",
value = false,
callback = function(value)
playerEspOn = value
if not value then clearESPByTag("Player") end
end,
})
ESPTab:CreateColorPicker({
name = "Player ESP Farbe",
flag = "PlayerESPColor",
color = playerEspColor,
callback = function(col)
playerEspColor = col
end,
})
ESPTab:CreateToggle({
name = "Vehicle ESP (Modell, Fahrer & Distanz)",
flag = "VehicleESP",
value = false,
callback = function(value)
vehicleEspOn = value
if not value then clearESPByTag("Vehicle") end
end,
})
ESPTab:CreateColorPicker({
name = "Vehicle ESP Farbe",
flag = "VehicleESPColor",
color = vehicleEspColor,
callback = function(col)
vehicleEspColor = col
end,
})
ESPTab:CreateSlider({
name = "ESP Max Distanz",
flag = "ESPMaxDistance",
range = { 100, 6000 },
increment = 100,
value = 3000,
callback = function(value)
espMaxDistance = value
end,
})

ESPTab:CreateSection({ name = "Kamera & Licht" })
ESPTab:CreateToggle({
name = "Fullbright (Immer hell)",
flag = "VisualFullbright",
value = false,
callback = function(value)
fullbrightOn = value
if not value then
Lighting.Brightness = origLighting.Brightness
Lighting.ClockTime = origLighting.ClockTime
Lighting.GlobalShadows = origLighting.GlobalShadows
Lighting.Ambient = origLighting.Ambient
end
end,
})
ESPTab:CreateToggle({
name = "No Fog (Nebel entfernen)",
flag = "VisualNoFog",
value = false,
callback = function(value)
noFogOn = value
if not value then
Lighting.FogEnd = origLighting.FogEnd
end
end,
})
ESPTab:CreateToggle({
name = "Custom FOV",
flag = "VisualCustomFOV",
value = false,
callback = function(value)
customFovOn = value
if not value and workspace.CurrentCamera then
workspace.CurrentCamera.FieldOfView = 70
end
end,
})
ESPTab:CreateSlider({
name = "FOV Wert",
flag = "VisualFOVValue",
range = { 40, 120 },
increment = 2,
value = 90,
callback = function(value)
customFovValue = value
end,
})
local freecamToggle = ESPTab:CreateToggle({
name = "Freecam (WASD + E/Q + Rechtsklick)",
flag = "VisualFreecam",
value = false,
callback = function(value)
freecamOn = value
local cam = workspace.CurrentCamera
if value and cam then
freecamPos = cam.CFrame.Position
local rx, ry, _ = cam.CFrame:ToEulerAnglesYXZ()
freecamRot = Vector2.new(rx, ry)
elseif cam then
cam.CameraType = Enum.CameraType.Custom
end
end,
})

WorldTab:CreateSection({ name = "Automation & Utility" })
WorldTab:CreateToggle({
name = "Anti-AFK Schutz",
description = "Verhindert den Kick nach 20 Minuten Inaktivität.",
flag = "UtilAntiAFK",
value = true,
callback = function(value)
antiAfkOn = value
end,
})
WorldTab:CreateToggle({
name = "Auto ProximityPrompts (Auto-Interaktion)",
description = "Löst Türen, Sitze und Items in deiner Nähe automatisch aus.",
flag = "UtilAutoPrompt",
value = false,
callback = function(value)
autoPromptOn = value
end,
})
WorldTab:CreateInput({
name = "Chat Spam Text",
value = "FE Suite v2.8",
flag = "UtilChatText",
callback = function(text)
chatSpamText = text
end,
})
WorldTab:CreateToggle({
name = "Chat Spammer",
flag = "UtilChatSpam",
value = false,
callback = function(value)
chatSpamOn = value
end,
})

WorldTab:CreateSection({ name = "Server Tools" })
WorldTab:CreateButton({
name = "Server betreten (Rejoin)",
callback = function()
TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end,
})
WorldTab:CreateButton({
name = "Server Hop (Neuer Server)",
callback = function()
pcall(function()
local url = "https://roblox.com" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
local data = HttpService:JSONDecode(game:HttpGet(url))
for _, srv in ipairs(data.data or {}) do
if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
break
end
end
end)
end,
})

FunTab:CreateSection({ name = "Fahrzeug Fun" })
FunTab:CreateButton({
name = "Rocket Boost (Auto nach vorn schießen)",
callback = function()
local v = getVehicle()
local movePart = v and getMovePart(v)
if movePart then
pcall(function()
movePart.Anchored = false
movePart.AssemblyLinearVelocity = movePart.CFrame.LookVector * 400
end)
pcall(function()
Window:Toast({ title = "Rocket Boost", subtitle = "Woooosh!", icon = "rocket" })
end)
end
end,
})
FunTab:CreateToggle({
name = "Fahrzeug Freezen (Anchor)",
description = "Friert dein Fahrzeug komplett ein (Anchored). Toggle aus = taut wieder auf.",
flag = "VehicleFreeze",
value = false,
callback = function(value)
vehicleFreezeOn = value
local v = getVehicle()
if v then
if value then
for _, part in ipairs(v:GetDescendants()) do
if part:IsA("BasePart") then
frozenVehicleParts[part] = part.Anchored
part.Anchored = true
end
end
else
unfreezeVehicle()
end
end
end,
})
FunTab:CreateButton({
name = "Fahrzeug zu mir holen (Bring)",
callback = function()
local v = getVehicle()
local root = getRoot()
if v and root then
zeroVelocity(v)
v:PivotTo(CFrame.new(root.CFrame.Position + root.CFrame.LookVector * 8 + Vector3.new(0, 2, 0)))
end
end,
})

FunTab:CreateSection({ name = "Teleport & Welt" })
FunTab:CreateButton({
name = "Position speichern",
callback = function()
local root = getRoot()
if root then
savedPosition = root.CFrame
pcall(function()
Window:Toast({ title = "Position gespeichert", subtitle = "Nutze 'Zurück zur Position' zum Teleport", icon = "map-pin" })
end)
end
end,
})
FunTab:CreateButton({
name = "Zurück zur Position (Teleport)",
callback = function()
local root = getRoot()
if root and savedPosition then
zeroVelocity(getChar())
root.CFrame = savedPosition + Vector3.new(0, 3, 0)
end
end,
})
FunTab:CreateToggle({
name = "Moon Gravity (Niedrige Schwerkraft)",
flag = "FunMoonGravity",
value = false,
callback = function(value)
moonGravityOn = value
if not value then
workspace.Gravity = originalGravity
end
end,
})

FunTab:CreateSection({ name = "Kamera & Effekte" })
FunTab:CreateToggle({
name = "Kamera-Spin (Kamera dreht sich)",
flag = "FunCameraSpin",
value = false,
callback = function(value)
cameraSpinOn = value
if not value then
cameraSpinAngle = 0
end
end,
})
FunTab:CreateSlider({
name = "Kamera-Spin Geschwindigkeit",
flag = "FunCameraSpinSpeed",
range = { 5, 180 },
increment = 5,
value = 30,
callback = function(value)
cameraSpinSpeed = value
end,
})
FunTab:CreateToggle({
name = "Player Trail (Neon-Spur hinter dir)",
flag = "FunTrail",
value = false,
callback = function(value)
playerTrailOn = value
if value then
enableTrail()
else
disableTrail()
end
end,
})
FunTab:CreateToggle({
name = "Self Glow (Lila Highlight auf dir)",
flag = "FunSelfGlow",
value = false,
callback = function(value)
selfGlowOn = value
if not value and glowHighlight then
pcall(function() glowHighlight:Destroy() end)
glowHighlight = nil
end
end,
})

FunTab:CreateSection({ name = "Utility Fun" })
FunTab:CreateToggle({
name = "Auto Clicker",
description = "Klickt automatisch mit einstellbarer Klicks-pro-Sekunde.",
flag = "FunAutoClicker",
value = false,
callback = function(value)
autoClickerOn = value
end,
})
FunTab:CreateSlider({
name = "Auto Clicker CPS",
flag = "FunAutoClickerCPS",
range = { 1, 50 },
increment = 1,
value = 10,
callback = function(value)
autoClickerCPS = value
end,
})
FunTab:CreateToggle({
name = "Ultra Zoom (Kamera maximal rauszoomen)",
flag = "FunUltraZoom",
value = false,
callback = function(value)
ultraZoomOn = value
if not value then
LocalPlayer.CameraMaxZoomDistance = originalZoom
end
end,
})
FunTab:CreateSlider({
name = "Ultra Zoom Distanz",
flag = "FunUltraZoomValue",
range = { 200, 2000 },
increment = 50,
value = 500,
callback = function(value)
ultraZoomValue = value
end,
})

RivieraTab:CreateSection({ name = "Italian Riviera — Game Features" })
RivieraTab:CreateToggle({
name = "Infinite Stamina",
description = "Spammt SetSprinting(false) an den Server — Stamina läuft nie runter.",
flag = "RivieraInfStamina",
value = false,
callback = function(value)
rivieraStaminaOn = value
end,
})
RivieraTab:CreateToggle({
name = "Torino Koala Urban Spawnen",
description = "Spawnt den Torino Koala Urban über den Car Dealer (Toggle an = spawnen, aus = Menü schließen).",
flag = "RivieraSpawnKoala",
value = false,
callback = function(value)
if value then
rivieraSpawnCar("Torino Koala Urban")
end
end,
})
RivieraTab:CreateButton({
name = "Car-Spawn Panel öffnen/schließen",
callback = function()
rivieraSpawnCar("Torino Koala Urban")
end,
})
RivieraTab:CreateInput({
name = "Eigenes Auto (Genauer Name)",
placeholder = "z.B. Torino Koala Urban",
flag = "RivieraCustomCar",
callback = function(text)
if text and text ~= "" then
rivieraSpawnCar(text)
end
end,
})
RivieraTab:CreateToggle({
name = "Auto-Respawn (2x Remote + automatisch)",
description = "Feuert das Remote 2x, danach automatisch weiter. Toggle zum Stoppen.",
flag = "RivieraAutoRespawn",
value = false,
callback = function(value)
rivieraAutoRespawn = value
if value then
rivieraSpawnCar("Torino Koala Urban")
end
end,
})

TeleportTab:CreateSection({ name = "Teleport Ziele (NX_GPSPoints)" })
local tpTargets = {
"BUSCOMPANY",
"CARABINIERI BASE",
"CARDEALERSHIP",
"CLUB",
"EMS STATION",
"Foodguy#1",
"Foodguy#2",
"Foodguy#3",
"Foodguy#4",
"Foodguy#5",
"GASSTATION#1",
"GASSTATION#2",
"GASSTATION#3",
"GUN DEALER#1",
"GUN DEALER#2",
"GUN DEALER#3",
"GUN DEALER#4",
"GUN DEALER#5",
"GUN DEALER#6",
"HIGHWAY#1",
"HIGHWAY#10",
"HIGHWAY#11",
"HIGHWAY#12",
"HIGHWAY#13",
"HIGHWAY#14",
"HIGHWAY#15",
"HIGHWAY#16",
"HIGHWAY#17",
"HIGHWAY#18",
"HIGHWAY#19",
"HIGHWAY#2",
"HIGHWAY#3",
"HIGHWAY#4",
"HIGHWAY#5",
"HIGHWAY#6",
"HIGHWAY#7",
"HIGHWAY#8",
"HIGHWAY#9",
"LARGO SARAGAT#1",
"LARGO SARAGAT#2",
"LARGO SARAGAT#3",
"LARGO SARAGAT#4",
"LARGO SARAGAT#5",
"LARGO SARAGAT#6",
"MECHANIC#1",
"MECHANIC#2",
"MILITARY BASE",
"POLICE STATION",
"PREFETTURA",
"PROVINCE ROAD#1",
"PROVINCE ROAD#10",
"PROVINCE ROAD#11",
"PROVINCE ROAD#2",
"PROVINCE ROAD#3",
"PROVINCE ROAD#4",
"PROVINCE ROAD#5",
"PROVINCE ROAD#6",
"PROVINCE ROAD#7",
"PROVINCE ROAD#8",
"PROVINCE ROAD#9",
"STATE ROAD#1",
"STATE ROAD#2",
"STATE ROAD#3",
"TRUCKCOMPANY",
"VIA COLOMBO#1",
"VIA COLOMBO#2",
"VIA COLOMBO#3",
"VIA COLOMBO#4",
"VIA DANTE#1",
"VIA DANTE#2",
"VIA DEI FIORI#1",
"VIA DEI FIORI#2",
"VIA DEI FIORI#3",
"VIA DEI GIRASOLI#1",
"VIA DEI GIRASOLI#2",
"VIA DEI GIRASOLI#3",
"VIA DEI GIRASOLI#4",
"VIA DEI GIRASOLI#5",
"VIA DEI GIRASOLI#6",
"VIA DEI GIRASOLI#7",
"VIA DEI GIRASOLI#8",
"VIA DEI GIRASOLI#9",
"VIA DELLA CITTA'#1",
"VIA DELLA CITTA'#2",
"VIA DELLA CITTA'#3",
"VIA SANT'ANTONIO#1",
"VIA SANT'ANTONIO#2",
"VIA SANT'ANTONIO#3",
"VIALE DEL PREFETTO#1",
"VIALE VESPUCCI#1",
"VIALE VESPUCCI#2",
"VIALE VESPUCCI#3",
}

local function teleportToGps(name)
local rs = game:GetService("ReplicatedStorage")
local gpsFolder = rs:FindFirstChild("NX_GPSPoints")
local target = gpsFolder and gpsFolder:FindFirstChild(name)
if not target then return end
local root = getRoot()
if not root then return end
local basePos = target:IsA("BasePart") and target.Position or (target:IsA("Model") and target:GetPivot().Position)
local function offsetSpots()
return { Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0), Vector3.new(0, 0, 4), Vector3.new(0, 0, -4) }
end
zeroVelocity(getChar())
pcall(function()
root.CFrame = CFrame.new(basePos + Vector3.new(0, 4, 0))
end)
pcall(function()
Window:Toast({ title = "Teleport", subtitle = name, icon = "map-pin" })
end)
end

for _, name in ipairs(tpTargets) do
TeleportTab:CreateButton({
name = name,
callback = function()
teleportToGps(name)
end,
})
end

SettingsTab:CreateSection({ name = "Hotkeys anpassen" })
SettingsTab:CreateKeybind({
name = "Vehicle Touch Fling Hotkey",
flag = "KeyVehicleFling",
value = keyVehicleFling,
onChanged = function(key)
keyVehicleFling = key
end,
})
SettingsTab:CreateKeybind({
name = "Walkfling Hotkey",
flag = "KeyWalkFling",
value = keyWalkFling,
onChanged = function(key)
keyWalkFling = key
end,
})
SettingsTab:CreateKeybind({
name = "Vehicle Noclip Hotkey",
flag = "KeyVehicleNoclip",
value = keyVehicleNoclip,
onChanged = function(key)
keyVehicleNoclip = key
end,
})
SettingsTab:CreateKeybind({
name = "Vehicle Fly Hotkey",
flag = "KeyVehicleFly",
value = keyVehicleFly,
onChanged = function(key)
keyVehicleFly = key
end,
})
SettingsTab:CreateKeybind({
name = "Player Fly Hotkey",
flag = "KeyPlayerFly",
value = keyPlayerFly,
onChanged = function(key)
keyPlayerFly = key
end,
})
SettingsTab:CreateKeybind({
name = "Player Noclip Hotkey",
flag = "KeyPlayerNoclip",
value = keyPlayerNoclip,
onChanged = function(key)
keyPlayerNoclip = key
end,
})
SettingsTab:CreateKeybind({
name = "Freecam Hotkey",
flag = "KeyFreecam",
value = keyFreecam,
onChanged = function(key)
keyFreecam = key
end,
})
SettingsTab:CreateKeybind({
name = "Speed Boost Hotkey (Halten)",
flag = "KeyVehicleBoost",
value = keyVehicleBoost,
onChanged = function(key)
keyVehicleBoost = key
end,
})
SettingsTab:CreateKeybind({
name = "Handbremse Hotkey (Halten)",
flag = "KeyVehicleBrake",
value = keyVehicleBrake,
onChanged = function(key)
keyVehicleBrake = key
end,
})
SettingsTab:CreateKeybind({
name = "Vehicle Jump Hotkey",
flag = "KeyVehicleJump",
value = keyVehicleJump,
onChanged = function(key)
keyVehicleJump = key
end,
})

SettingsTab:CreateSection({ name = "Skript Steuerung" })
SettingsTab:CreateButton({
name = "Notfall-Reset (Alle Physik-Modi aus)",
callback = function()
stopFlingMode()
vehicleToggle:Set(false)
flyToggle:Set(false)
noclipToggle:Set(false)
walkToggle:Set(false)
playerFlyToggle:Set(false)
playerNoclipToggle:Set(false)
freecamToggle:Set(false)
disablePassengerDrive()
disableSeatKickProtect()
unfreezeVehicle()
disableTrail()
if glowHighlight then pcall(function() glowHighlight:Destroy() end) glowHighlight = nil end
workspace.Gravity = originalGravity
restoreNoclipParts()
restorePlayerNoclip()
pcall(function()
Window:Toast({
title = "Notfall-Reset",
subtitle = "Alle Physik-Modi deaktiviert",
icon = "refresh-cw",
})
end)
end,
})
SettingsTab:CreateButton({
name = "Skript entladen",
callback = function()
pcall(function()
Window:Popup({
title = "Skript entladen?",
subtitle = "Alle aktiven Funktionen werden beendet",
content = "Möchtest du die Universal FE & Vehicle Suite v2.8 PREMIUM wirklich vollständig schließen? Alle ESP-Markierungen, Noclip-Änderungen, Schutz-Module und Hotkeys werden zurückgesetzt.",
icon = "power",
options = {
{
text = "Abbrechen",
style = "neutral",
},
{
text = "Ja, Unload",
style = "danger",
callback = function()
executeUnload()
end,
},
},
})
end)
end,
})

table.insert(mainConnections, LocalPlayer.Idled:Connect(function()
if antiAfkOn and not unloaded then
pcall(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())
end)
end
end))

table.insert(mainConnections, UserInputService.InputBegan:Connect(function(input, processed)
if unloaded then return end
if input.UserInputType == Enum.UserInputType.MouseButton1 and playerClickTpOn and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
local mouse = LocalPlayer:GetMouse()
local root = getRoot()
if mouse and mouse.Hit and root then
root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
end
return
end
if processed then return end
if matchesBind(input, keyVehicleFling) then
local newState = not flingModeOn
vehicleToggle:Set(newState)
pcall(function()
Window:Toast({
title = "Vehicle Fling",
subtitle = newState and "Aktiviert" or "Deaktiviert",
icon = "zap",
})
end)
elseif matchesBind(input, keyWalkFling) then
local newState = not walkFlingOn
walkToggle:Set(newState)
pcall(function()
Window:Toast({
title = "Walkfling",
subtitle = newState and "Aktiviert" or "Deaktiviert",
icon = "user",
})
end)
elseif matchesBind(input, keyVehicleNoclip) then
local newState = not vehicleNoclipOn
noclipToggle:Set(newState)
pcall(function()
Window:Toast({
title = "Vehicle Noclip",
subtitle = newState and "Aktiviert (Reifen aktiv)" or "Deaktiviert",
icon = "car",
})
end)
elseif matchesBind(input, keyVehicleFly) then
local newState = not vehicleFlyOn
flyToggle:Set(newState)
pcall(function()
Window:Toast({
title = "Vehicle Fly",
subtitle = newState and "Aktiviert" or "Deaktiviert",
icon = "wind",
})
end)
elseif matchesBind(input, keyPlayerFly) then
local newState = not playerFlyOn
playerFlyToggle:Set(newState)
pcall(function()
Window:Toast({
title = "Player Fly",
subtitle = newState and "Aktiviert" or "Deaktiviert",
icon = "feather",
})
end)
elseif matchesBind(input, keyPlayerNoclip) then
local newState = not playerNoclipOn
playerNoclipToggle:Set(newState)
pcall(function()
Window:Toast({
title = "Player Noclip",
subtitle = newState and "Aktiviert" or "Deaktiviert",
icon = "ghost",
})
end)
elseif matchesBind(input, keyFreecam) then
local newState = not freecamOn
freecamToggle:Set(newState)
pcall(function()
Window:Toast({
title = "Freecam",
subtitle = newState and "Aktiviert" or "Deaktiviert",
icon = "camera",
})
end)
elseif matchesBind(input, keyVehicleJump) and vehicleJumpOn then
local vehicle = getVehicle()
local movePart = vehicle and getMovePart(vehicle)
if movePart then
local vel = movePart.AssemblyLinearVelocity
movePart.AssemblyLinearVelocity = Vector3.new(vel.X, vehicleJumpPower, vel.Z)
end
end
end))

table.insert(mainConnections, UserInputService.JumpRequest:Connect(function()
if unloaded or not playerInfJumpOn then return end
local hum = getHum()
if hum and not hum.Sit then
hum:ChangeState(Enum.HumanoidStateType.Jumping)
end
end))

local lastStatUpdate = 0
table.insert(mainConnections, RunService.Heartbeat:Connect(function(dt)
if unloaded then return end
local vehicle = getVehicle()
if flingModeOn and vehicle and vehicle ~= touchConnsVehicle then
bindTouchDetection()
end
if flingModeOn then flingTick() end
protectionTick()
playerTick(dt)
vehicleNoclipTick()
seatKickProtectTick()
passengerDriveTick()
vehicleExtrasTick()
funExtrasTick(dt)
rivieraTick()
updateESPTick()
visualAndWorldTick(dt)
utilityTick()
local now = os.clock()
if now - lastStatUpdate >= 0.2 and vehicleStatusStat then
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
title = "FE & Vehicle Suite v2.8 PREMIUM Geladen",
subtitle = "Protection, Ram-Fling, Loop-TP Fling All, Italian Riviera & Teleport aktiv",
icon = "sparkles",
})
end)
end)

if not ok then
print("### SUITE-FEHLER: " .. tostring(err))
end
print("### SUITE-ENDE erreicht (ok=" .. tostring(ok) .. ")")