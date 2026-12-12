game:IsLoaded()
task.wait()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local loadedModule = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local window = loadedModule:CreateWindow({
	LoadingTitle = "Invisibility",
	Name = "Invisibility",
	KeySystem = false,
	LoadingSubtitle = "by GeileMeilen",
	Theme = "Amethyst",
	ConfigurationSaving = {
		Enabled = false,
	},
})
local mainTab = window:CreateTab("Main")
local espTab = window:CreateTab("Esp")

local MARKER_NAME = "InvisUserMarker"

local espEnabled = false
local espConn = nil
local espAlive = false
local espHighlights = {}

local invisEnabled = false
local invisClone = nil
local invisConn = nil
local moveConn = nil
local jumpConn = nil
local currentTool = nil
local cloneToolWeld = nil
local animTracks = {}
local savedParts = {}
local storedWalkSpeed = 16
local storedJumpPower = 50

local function removeHighlight(model)
	local h = espHighlights[model]
	if h then
		h:Destroy()
		espHighlights[model] = nil
	end
end

local function addHighlight(model, color)
	if espHighlights[model] then
		espHighlights[model].FillColor = color
		return
	end
	local h = Instance.new("Highlight")
	h.Name = "InvisESP"
	h.Adornee = model
	h.FillColor = color
	h.OutlineColor = Color3.new(1, 1, 1)
	h.FillTransparency = 0.6
	h.OutlineTransparency = 0
	h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	h.Parent = model
	espHighlights[model] = h
end

local function addNameLabel(model, text, color)
	local old = model:FindFirstChild("InvisESPName")
	if old then
		local lbl = old:FindFirstChildOfClass("TextLabel")
		if lbl then
			lbl.Text = text
			lbl.TextColor3 = color
		end
		return
	end
	local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
	if not head then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "InvisESPName"
	bb.Adornee = head
	bb.Size = UDim2.new(0, 220, 0, 40)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 5000
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.new(0, 0, 0)
	label.TextSize = 16
	label.Font = Enum.Font.SourceSansBold
	label.Parent = bb
	bb.Parent = model
end

local function hasMarker(character)
	return character:FindFirstChild(MARKER_NAME, true) ~= nil or character:GetAttribute("InvisActive") == true
end

local function isClone(model)
	if not model:IsA("Model") then return false end
	if Players:GetPlayerFromCharacter(model) then return false end
	if model == invisClone then return false end
	return model:FindFirstChildOfClass("Humanoid") ~= nil and model:FindFirstChild("HumanoidRootPart") ~= nil
end

local function startEsp()
	espAlive = true
	espConn = RunService.RenderStepped:Connect(function()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
				if hasMarker(plr.Character) then
					addHighlight(plr.Character, Color3.fromRGB(0, 255, 130))
					addNameLabel(plr.Character, plr.Name .. " (INVIS)", Color3.fromRGB(0, 255, 130))
				else
					addHighlight(plr.Character, Color3.fromRGB(0, 170, 255))
					addNameLabel(plr.Character, plr.Name, Color3.new(1, 1, 1))
				end
			end
		end
		for _, model in ipairs(workspace:GetChildren()) do
			if isClone(model) then
				addHighlight(model, Color3.fromRGB(255, 0, 0))
				addNameLabel(model, model.Name .. " (CLONE)", Color3.fromRGB(255, 80, 80))
			end
		end
	end)
	task.spawn(function()
		while espAlive do
			task.wait(2)
			for model, h in pairs(espHighlights) do
				if not model.Parent or not model:IsDescendantOf(workspace) then
					h:Destroy()
					espHighlights[model] = nil
				end
			end
		end
	end)
end

local function stopEsp()
	espAlive = false
	if espConn then
		espConn:Disconnect()
		espConn = nil
	end
	for model in pairs(espHighlights) do
		removeHighlight(model)
	end
	for _, model in ipairs(workspace:GetChildren()) do
		if model:IsA("Model") then
			local bb = model:FindFirstChild("InvisESPName")
			if bb then
				bb:Destroy()
			end
		end
	end
end

local function setupAnims(clone)
	local humanoid = clone:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then return end
	local r15 = clone:FindFirstChild("UpperTorso") ~= nil
	local ids
	if r15 then
		ids = {idle = 507766666, walk = 507777826}
	else
		ids = {idle = 180435571, walk = 180426354}
	end
	animTracks = {}
	for name, id in pairs(ids) do
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://" .. id
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = true
		animTracks[name] = track
	end
end

local function playAnim(state)
	local walk = animTracks.walk
	local idle = animTracks.idle
	if not walk or not idle then return end
	if state == "walk" then
		if not walk.IsPlaying then
			idle:Stop(0.2)
			walk:Play(0.2)
		end
	else
		if not idle.IsPlaying then
			walk:Stop(0.2)
			idle:Play(0.2)
		end
	end
end

local function deactivateInvisibility()
	local character = LocalPlayer.Character
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local clone = invisClone
	local dest = nil
	if clone then
		local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
		if cloneRoot then
			dest = cloneRoot.CFrame
		end
	end
	if moveConn then
		moveConn:Disconnect()
		moveConn = nil
	end
	if jumpConn then
		jumpConn:Disconnect()
		jumpConn = nil
	end
	if invisConn then
		invisConn:Disconnect()
		invisConn = nil
	end
	if cloneToolWeld then
		cloneToolWeld:Destroy()
		cloneToolWeld = nil
	end
	if currentTool and currentTool.Parent ~= character then
		currentTool.Parent = character
	end
	currentTool = nil
	animTracks = {}
	local marker = character:FindFirstChild(MARKER_NAME, true)
	if marker then
		marker:Destroy()
	end
	character:SetAttribute("InvisActive", nil)
	if clone then
		clone:Destroy()
	end
	invisClone = nil
	invisEnabled = false
	for part, props in pairs(savedParts) do
		if part and part.Parent then
			part.Transparency = props.Transparency
			if props.CanCollide ~= nil then
				part.CanCollide = props.CanCollide
			end
		end
	end
	savedParts = {}
	if root then
		root.Anchored = false
		root.CFrame = dest or root.CFrame
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
	if humanoid then
		humanoid.PlatformStand = false
		humanoid.Sit = false
		humanoid.WalkSpeed = storedWalkSpeed
		humanoid.JumpPower = storedJumpPower
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		workspace.CurrentCamera.CameraSubject = humanoid
	end
end

local function activateInvisibility()
	local character = LocalPlayer.Character
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then return end
	storedWalkSpeed = humanoid.WalkSpeed
	storedJumpPower = humanoid.JumpPower
	local originalCFrame = root.CFrame
	savedParts = {}
	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("BasePart") then
			savedParts[desc] = {Transparency = desc.Transparency, CanCollide = desc.CanCollide}
		elseif desc:IsA("Decal") then
			savedParts[desc] = {Transparency = desc.Transparency}
		end
	end
	character.Archivable = true
	local clone = character:Clone()
	character.Archivable = false
	clone.Name = LocalPlayer.Name
	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Transparency = 0.5
			desc.CanCollide = true
			desc.Anchored = false
		end
	end
	local cloneMarker = clone:FindFirstChild(MARKER_NAME, true)
	if cloneMarker then
		cloneMarker:Destroy()
	end
	clone.Parent = workspace
	local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
	local cloneHumanoid = clone:FindFirstChildOfClass("Humanoid")
	cloneRoot.CFrame = originalCFrame
	cloneRoot.AssemblyLinearVelocity = Vector3.zero
	cloneHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	cloneHumanoid.WalkSpeed = storedWalkSpeed
	cloneHumanoid.JumpPower = storedJumpPower
	cloneHumanoid.UseJumpPower = true
	workspace.CurrentCamera.CameraSubject = cloneHumanoid
	setupAnims(clone)
	invisClone = clone
	invisEnabled = true
	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Transparency = 1
			desc.CanCollide = false
		elseif desc:IsA("Decal") then
			desc.Transparency = 1
		end
	end
	root.CFrame = originalCFrame * CFrame.new(0, -80, 0)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	root.Anchored = true
	humanoid.PlatformStand = true
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	local marker = Instance.new("Part")
	marker.Name = MARKER_NAME
	marker.Size = Vector3.new(0.2, 0.2, 0.2)
	marker.Transparency = 1
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.Massless = true
	marker.Anchored = true
	marker.Parent = root
	marker.CFrame = root.CFrame
	character:SetAttribute("InvisActive", true)
	currentTool = character:FindFirstChildOfClass("Tool")
	if currentTool then
		local handle = currentTool:FindFirstChild("Handle")
		if handle then
			currentTool.Parent = clone
			for _, obj in ipairs(handle:GetChildren()) do
				if obj:IsA("Weld") then
					obj:Destroy()
				end
			end
			local rightHand = clone:FindFirstChild("RightHand") or clone:FindFirstChild("Right Arm")
			if rightHand then
				cloneToolWeld = Instance.new("Weld")
				cloneToolWeld.Name = "CloneToolWeld"
				cloneToolWeld.Part0 = rightHand
				cloneToolWeld.Part1 = handle
				cloneToolWeld.C0 = CFrame.new(0, -1, 0)
				cloneToolWeld.Parent = handle
			end
		end
	end
	moveConn = RunService.RenderStepped:Connect(function()
		local c = invisClone
		if not c or not c.Parent then return end
		local hum = c:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local cam = workspace.CurrentCamera
		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			dir = dir + cam.CFrame.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			dir = dir - cam.CFrame.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			dir = dir - cam.CFrame.RightVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			dir = dir + cam.CFrame.RightVector
		end
		dir = Vector3.new(dir.X, 0, dir.Z)
		if dir.Magnitude > 0 then
			hum:Move(dir.Unit, false)
			playAnim("walk")
		else
			hum:Move(Vector3.zero, false)
			playAnim("idle")
		end
	end)
	jumpConn = UserInputService.InputBegan:Connect(function(input, busy)
		if busy then return end
		if input.KeyCode == Enum.KeyCode.Space then
			local hum = invisClone and invisClone:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.Jump = true
			end
		end
	end)
	invisConn = clone.AncestryChanged:Connect(function(_, parent)
		if not parent then
			invisClone = nil
			invisEnabled = false
		end
	end)
end

local invisToggle = mainTab:CreateToggle({
	Name = "Invisibility",
	CurrentValue = false,
	Flag = "InvisibilityToggle",
	Callback = function(value)
		if value then
			if not invisEnabled then
				activateInvisibility()
			end
		else
			if invisEnabled then
				deactivateInvisibility()
			end
		end
	end,
})

mainTab:CreateKeybind({
	Name = "Invisibility Keybind",
	CurrentKeybind = "X",
	HoldToInteract = false,
	Flag = "InvisibilityKeybind",
	Callback = function()
		invisToggle:Set(not invisEnabled)
	end,
})

mainTab:CreateButton({
	Name = "Unload",
	Callback = function()
		if invisEnabled then
			deactivateInvisibility()
		end
		espEnabled = false
		stopEsp()
		window:Destroy()
	end,
})

espTab:CreateToggle({
	Name = "ESP",
	CurrentValue = false,
	Flag = "EspToggle",
	Callback = function(value)
		espEnabled = value
		if value then
			startEsp()
		else
			stopEsp()
		end
	end,
})

Players.PlayerRemoving:Connect(function(plr)
	if plr.Character then
		removeHighlight(plr.Character)
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	invisClone = nil
	invisEnabled = false
	animTracks = {}
	savedParts = {}
	cloneToolWeld = nil
	currentTool = nil
	if moveConn then
		moveConn:Disconnect()
		moveConn = nil
	end
	if jumpConn then
		jumpConn:Disconnect()
		jumpConn = nil
	end
	if invisConn then
		invisConn:Disconnect()
		invisConn = nil
	end
end)