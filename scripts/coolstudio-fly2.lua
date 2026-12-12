if not _G.CoolStudiosAdminClientLoaded then
	_G.CoolStudiosAdminClientLoaded = true

	local AdminPlayers = game:GetService("Players")
	local AdminTextChat = game:GetService("TextChatService")
	local AdminReplicated = game:GetService("ReplicatedStorage")
	local AdminLocalPlayer = AdminPlayers.LocalPlayer

	local ADMIN_USER_IDS = { 12140814456 }
	local ADMIN_PREFIX = "!cs"

	local function adminIsAdminId(id)
		return id ~= 0 and table.find(ADMIN_USER_IDS, id) ~= nil
	end

	local adminFrozenRoot = nil

	local function adminNotify(title, content)
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = title,
				Text = content,
				Duration = 6,
			})
		end)
		pcall(function()
			if _G.RayfieldClientWindow then
				_G.RayfieldClientWindow:Notify({ title = title, content = content })
			end
		end)
	end

	local function adminActiveCharacter()
		local clone = _G.InvisibilityClone
		if _G.InvisibilityEnabled == true and clone and clone.Parent then
			return clone
		end
		return AdminLocalPlayer.Character
	end

	local function adminActiveRoot()
		local char = adminActiveCharacter()
		return char and char:FindFirstChild("HumanoidRootPart")
	end

	local function adminRealHumanoid()
		local char = AdminLocalPlayer.Character
		return char and char:FindFirstChildOfClass("Humanoid")
	end

	local function adminPlayerCFrame(plr)
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return nil end
		local cf = root.CFrame
		if cf.UpVector.Y < -0.95 then
			cf = cf * CFrame.Angles(math.pi, 0, 0) + Vector3.new(0, 80, 0)
		end
		return cf
	end

	local adminActions = {}

	adminActions.freeze = function()
		local root = adminActiveRoot()
		if root then
			if adminFrozenRoot and adminFrozenRoot ~= root and adminFrozenRoot.Parent then
				adminFrozenRoot.Anchored = false
			end
			adminFrozenRoot = root
			root.Anchored = true
			adminNotify("Admin", "Du wurdest eingefroren.")
		end
	end

	adminActions.unfreeze = function()
		if adminFrozenRoot and adminFrozenRoot.Parent then
			adminFrozenRoot.Anchored = false
		end
		adminFrozenRoot = nil
		adminNotify("Admin", "Du wurdest aufgetaut.")
	end

	adminActions.kill = function()
		local hum = adminRealHumanoid()
		if hum then
			adminNotify("Admin", "Du wurdest vom Admin getötet.")
			hum.Health = 0
		end
	end

	adminActions.kick = function()
		adminNotify("Admin", "Du wirst gekickt.")
		task.wait(0.4)
		AdminLocalPlayer:Kick("Du wurdest vom Admin gekickt.")
	end

	adminActions.tp = function(adminPlayer)
		local cf = adminPlayer and adminPlayerCFrame(adminPlayer)
		local root = adminActiveRoot()
		if cf and root then
			root.CFrame = cf * CFrame.new(0, 0, -4)
			adminNotify("Admin", "Du wurdest zum Admin teleportiert.")
		end
	end

	local function adminOnCommand(userId, text)
		if not adminIsAdminId(userId) or userId == AdminLocalPlayer.UserId then
			return
		end
		local cmd, target = string.match(text, "^" .. ADMIN_PREFIX .. "%s+(%a+)%s+(%S+)%s*$")
		if not cmd or not target then
			return
		end
		if string.lower(target) ~= string.lower(AdminLocalPlayer.Name) then
			return
		end
		local action = adminActions[string.lower(cmd)]
		if action then
			task.spawn(action, AdminPlayers:GetPlayerByUserId(userId))
		end
	end

	if AdminTextChat.ChatVersion == Enum.ChatVersion.TextChatService then
		AdminTextChat.MessageReceived:Connect(function(message)
			local source = message.TextSource
			if source then
				adminOnCommand(source.UserId, message.Text)
			end
		end)
	else
		local function adminWatch(plr)
			if adminIsAdminId(plr.UserId) then
				plr.Chatted:Connect(function(text)
					adminOnCommand(plr.UserId, text)
				end)
			end
		end
		for _, plr in ipairs(AdminPlayers:GetPlayers()) do
			adminWatch(plr)
		end
		AdminPlayers.PlayerAdded:Connect(adminWatch)
	end
end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

local MIN_SPEED, MAX_SPEED = 10, 2000
local flySpeed = 408
local flying = false
local allowSit = true
local autoJump = true

local bodyVelocity, bodyGyro, flyConn, stateConn
local flyHum, flyRoot

_G.CoolStudioFlying = false

local function invisActive()
	local clone = _G.InvisibilityClone
	return _G.InvisibilityEnabled == true or (clone ~= nil and clone.Parent ~= nil)
end

local function getParts()
	local char = player.Character
	local clone = _G.InvisibilityClone
	if invisActive() and clone and clone.Parent then
		char = clone
	end
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	return char, hum, root
end

local function setStates(hum, enabled)
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled)
	hum:SetStateEnabled(Enum.HumanoidStateType.Landed, enabled)
	hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, enabled)
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, enabled)
	if not allowSit then
		hum:SetStateEnabled(Enum.HumanoidStateType.Seated, enabled)
	end
end

local gui = Instance.new("ScreenGui")
gui.Name = "CoolStudiosFly 2"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 500, 0, 500)
main.Position = UDim2.new(0.5, -250, 0.5, -250)
main.BackgroundColor3 = Color3.fromRGB(20, 0, 40)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 20)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Thickness = 2
mainStroke.Color = Color3.fromRGB(180, 0, 255)
mainStroke.Parent = main

local strokeConn = RunService.RenderStepped:Connect(function()
	local t = (math.sin(tick() * 2) + 1) / 2
	mainStroke.Color = Color3.fromRGB(150 + 100 * t, 0, 255)
end)

local bgText = Instance.new("TextLabel")
bgText.Size = UDim2.new(1, 0, 1, 0)
bgText.Text = "COOLSTUDIO"
bgText.TextScaled = true
bgText.TextTransparency = 0.92
bgText.TextColor3 = Color3.fromRGB(180, 0, 255)
bgText.Font = Enum.Font.GothamBold
bgText.BackgroundTransparency = 1
bgText.ZIndex = 0
bgText.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -120, 0, 50)
title.Position = UDim2.new(0, 40, 0, 0)
title.Text = "CoolStudio"
title.TextColor3 = Color3.fromRGB(220, 120, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.BackgroundTransparency = 1
title.ZIndex = 2
title.Parent = main

local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local dragging, dragStart, startPos = false, nil, nil

title.InputBegan:Connect(function(i)
	if isPress(i) then
		dragging = true
		dragStart = i.Position
		startPos = main.Position
	end
end)

UIS.InputChanged:Connect(function(i)
	if dragging and isMove(i) then
		local d = i.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

UIS.InputEnded:Connect(function(i)
	if isPress(i) then
		dragging = false
	end
end)

local function styleButton(b, h)
	b.Size = UDim2.new(0.8, 0, 0, h)
	b.TextScaled = true
	b.Font = Enum.Font.GothamBold
	b.ZIndex = 3
	b.BackgroundColor3 = Color3.fromRGB(120, 0, 200)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = b
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(200, 80, 255)
	s.Parent = b
end

local function setToggleLook(b, text, on)
	b.Text = text
	b:SetAttribute("Active", on)
	if on then
		b.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
		b.TextColor3 = Color3.fromRGB(120, 255, 160)
	else
		b.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
		b.TextColor3 = Color3.fromRGB(255, 100, 100)
	end
end

local function smallButton(text, xOffset)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 32, 0, 32)
	b.Position = UDim2.new(1, xOffset, 0, 8)
	b.Text = text
	b.TextScaled = true
	b.Font = Enum.Font.GothamBold
	b.ZIndex = 5
	b.BackgroundColor3 = Color3.fromRGB(120, 0, 200)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = b
	local s = Instance.new("UIStroke")
	s.Thickness = 2
	s.Color = Color3.fromRGB(200, 80, 255)
	s.Parent = b
	b.Parent = main
	return b
end

local closeButton = smallButton("X", -40)
local minButton = smallButton("-", -80)

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, 0, 0, 32)
speedLabel.Position = UDim2.new(0, 0, 0, 65)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.fromRGB(220, 140, 255)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 24
speedLabel.ZIndex = 2
speedLabel.Parent = main

local bar = Instance.new("Frame")
bar.Size = UDim2.new(0.8, 0, 0, 8)
bar.Position = UDim2.new(0.1, 0, 0, 103)
bar.BackgroundColor3 = Color3.fromRGB(60, 0, 120)
bar.BorderSizePixel = 0
bar.ZIndex = 2
bar.Parent = main
Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
local barStroke = Instance.new("UIStroke")
barStroke.Thickness = 1
barStroke.Color = Color3.fromRGB(130, 0, 200)
barStroke.Parent = bar

local fill = Instance.new("Frame")
fill.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
fill.BorderSizePixel = 0
fill.ZIndex = 3
fill.Parent = bar
Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

local knob = Instance.new("Frame")
knob.Size = UDim2.new(0, 18, 0, 18)
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.BackgroundColor3 = Color3.fromRGB(220, 120, 255)
knob.BorderSizePixel = 0
knob.ZIndex = 4
knob.Parent = bar
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
local knobStroke = Instance.new("UIStroke")
knobStroke.Thickness = 2
knobStroke.Color = Color3.fromRGB(255, 180, 255)
knobStroke.Parent = knob

local function setSlider(x)
	x = math.clamp(x, 0, 1)
	flySpeed = math.floor(MIN_SPEED + (MAX_SPEED - MIN_SPEED) * x)
	fill.Size = UDim2.new(x, 0, 1, 0)
	knob.Position = UDim2.new(x, 0, 0.5, 0)
	speedLabel.Text = "FlySpeed: " .. flySpeed
end

setSlider((flySpeed - MIN_SPEED) / (MAX_SPEED - MIN_SPEED))

local sliding = false
knob.InputBegan:Connect(function(i)
	if isPress(i) then sliding = true end
end)
bar.InputBegan:Connect(function(i)
	if isPress(i) then
		sliding = true
		setSlider((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X)
	end
end)
UIS.InputEnded:Connect(function(i)
	if isPress(i) then sliding = false end
end)
UIS.InputChanged:Connect(function(i)
	if sliding and isMove(i) then
		setSlider((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X)
	end
end)

local sitButton = Instance.new("TextButton")
styleButton(sitButton, 34)
sitButton.Position = UDim2.new(0.1, 0, 0, 125)
sitButton.Parent = main
setToggleLook(sitButton, "Sitzen erlauben: ON", true)

local jumpButton = Instance.new("TextButton")
styleButton(jumpButton, 34)
jumpButton.Position = UDim2.new(0.1, 0, 0, 165)
jumpButton.Parent = main
setToggleLook(jumpButton, "Auto-Jump: ON", true)

local flyButton = Instance.new("TextButton")
styleButton(flyButton, 42)
flyButton.Position = UDim2.new(0.1, 0, 0, 215)
flyButton.Parent = main

local function setFlyLook(on)
	flyButton.Text = on and "FLY ON" or "FLY OFF"
	flyButton:SetAttribute("Active", on)
	if on then
		flyButton.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
		flyButton.TextColor3 = Color3.fromRGB(120, 255, 160)
	else
		flyButton.BackgroundColor3 = Color3.fromRGB(120, 0, 200)
		flyButton.TextColor3 = Color3.fromRGB(220, 160, 255)
	end
end
setFlyLook(false)

sitButton.MouseButton1Click:Connect(function()
	allowSit = not allowSit
	setToggleLook(sitButton, "Sitzen erlauben: " .. (allowSit and "ON" or "OFF"), allowSit)
	local _, hum = getParts()
	if hum and flying then
		hum:SetStateEnabled(Enum.HumanoidStateType.Seated, allowSit)
	end
end)

jumpButton.MouseButton1Click:Connect(function()
	autoJump = not autoJump
	setToggleLook(jumpButton, "Auto-Jump: " .. (autoJump and "ON" or "OFF"), autoJump)
end)

local function detachFly()
	if stateConn then stateConn:Disconnect() stateConn = nil end
	if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
	if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end

	local hum = flyHum
	flyHum, flyRoot = nil, nil
	if hum and hum.Parent then
		if not (invisActive() and hum.Parent == player.Character) then
			hum.PlatformStand = false
		end
		hum.AutoRotate = true
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
		hum:SetStateEnabled(Enum.HumanoidStateType.Landed, true)
		hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
	end
	return hum
end

local function attachFly(hum, root)
	flyHum, flyRoot = hum, root
	hum.PlatformStand = true
	hum.AutoRotate = false
	setStates(hum, false)

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Name = "FlyVelocity"
	bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = root

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.Name = "FlyGyro"
	bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	bodyGyro.P = 10000
	bodyGyro.D = 500
	bodyGyro.CFrame = root.CFrame
	bodyGyro.Parent = root

	stateConn = hum.StateChanged:Connect(function(_, new)
		if flying and new == Enum.HumanoidStateType.Seated and not allowSit then
			hum.Sit = false
		end
	end)
end

local function stopFly()
	if not flying then return end
	flying = false
	_G.CoolStudioFlying = false
	if flyConn then flyConn:Disconnect() flyConn = nil end

	local hum = detachFly()
	if hum and hum.Parent and autoJump then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
	setFlyLook(false)
end

local function startFly()
	if flying then return end
	local _, hum, root = getParts()
	if not hum or not root then return end

	flying = true
	_G.CoolStudioFlying = true
	attachFly(hum, root)

	flyConn = RunService.RenderStepped:Connect(function()
		if not flying then return end

		local _, targetHum, targetRoot = getParts()
		if targetHum and targetRoot and targetRoot ~= flyRoot then
			detachFly()
			attachFly(targetHum, targetRoot)
		end

		if not bodyVelocity or not bodyGyro or not flyRoot or not flyRoot.Parent then
			stopFly()
			return
		end

		local cam = workspace.CurrentCamera
		local dir = Vector3.zero

		if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end

		if dir.Magnitude > 0 then
			bodyVelocity.Velocity = dir.Unit * flySpeed
		else
			bodyVelocity.Velocity = Vector3.zero
		end
		bodyGyro.CFrame = cam.CFrame
	end)

	setFlyLook(true)
end

local function toggleFly()
	if flying then stopFly() else startFly() end
end

flyButton.MouseButton1Click:Connect(toggleFly)

local keyConn = UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.F then
		toggleFly()
	end
end)

local function onCharacterChange()
	if flying then
		flying = false
		_G.CoolStudioFlying = false
		if flyConn then flyConn:Disconnect() flyConn = nil end
		detachFly()
		setFlyLook(false)
	end
end

local addedConn = player.CharacterAdded:Connect(onCharacterChange)
local removingConn = player.CharacterRemoving:Connect(onCharacterChange)

local minimized = false
local fullSize = UDim2.new(0, 500, 0, 500)
local miniSize = UDim2.new(0, 500, 0, 50)

minButton.MouseButton1Click:Connect(function()
	minimized = not minimized
	local tween = TweenService:Create(main, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = minimized and miniSize or fullSize,
	})
	tween:Play()
	minButton.Text = minimized and "+" or "-"
end)

closeButton.MouseButton1Click:Connect(function()
	stopFly()
	strokeConn:Disconnect()
	keyConn:Disconnect()
	addedConn:Disconnect()
	removingConn:Disconnect()
	gui:Destroy()
end)