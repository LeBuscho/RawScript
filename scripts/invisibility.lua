if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "Invisibility",
	LoadingTitle = "Invisibility",
	LoadingSubtitle = "by GeileMeilen",
	Theme = "Amethyst",
	KeySystem = false,
	ConfigurationSaving = {
		Enabled = false,
	},
})

local Tab = Window:CreateTab("Main")

_G.InvisibilityEnabled = false
_G.InvisibilityClone = nil

local ANIM_IDS = {
	idle = "rbxassetid://507766666",
	walk = "rbxassetid://507777826",
	jump = "rbxassetid://507765000",
	fall = "rbxassetid://507767968",
}

local state = nil
local busy = false
local Toggle

local function loadTrack(animator, id, looped)
	local anim = Instance.new("Animation")
	anim.AnimationId = id
	local track = animator:LoadAnimation(anim)
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = looped
	return track
end

local function attachTool(tool)
	if not state or not state.clone.Parent then return end
	local handle = tool:FindFirstChild("Handle")
	local hand = state.clone:FindFirstChild("RightHand") or state.clone:FindFirstChild("Right Arm")
	if not handle or not hand then return end

	for _, obj in ipairs(handle:GetChildren()) do
		if obj:IsA("Weld") or obj:IsA("WeldConstraint") then
			obj:Destroy()
		end
	end
	tool.Parent = state.clone

	local weld = Instance.new("Weld")
	weld.Name = "CloneToolWeld"
	weld.Part0 = hand
	weld.Part1 = handle
	weld.C0 = CFrame.new(0, -1, 0)
	weld.Parent = handle
	state.tool = tool
end

local function releaseTool(char)
	local tool = state and state.tool
	if not tool then return end
	local handle = tool:FindFirstChild("Handle")
	if handle then
		local weld = handle:FindFirstChild("CloneToolWeld")
		if weld then weld:Destroy() end
	end
	if char and char.Parent and tool.Parent then
		tool.Parent = char
	end
	state.tool = nil
end

local function cleanup(restoreCharacter)
	local s = state
	if not s then return end
	state = nil

	for _, c in ipairs(s.connections) do
		c:Disconnect()
	end

	local char, hum, root = s.char, s.hum, s.root
	local cloneRoot = s.clone and s.clone:FindFirstChild("HumanoidRootPart")
	local target = cloneRoot and cloneRoot.CFrame

	state = s
	releaseTool(char)
	state = nil

	for _, track in pairs(s.tracks) do
		track:Stop(0)
	end

	_G.InvisibilityEnabled = false
	_G.InvisibilityClone = nil
	if s.clone then s.clone:Destroy() end

	if restoreCharacter and char and char.Parent and hum and hum.Parent and root and root.Parent then
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		if target then root.CFrame = target end

		for inst, props in pairs(s.saved) do
			if inst.Parent then
				for name, value in pairs(props) do
					inst[name] = value
				end
			end
		end

		hum.PlatformStand = false
		hum.Sit = false
		hum.WalkSpeed = s.walkSpeed
		hum.JumpPower = s.jumpPower
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		hum.HipHeight = s.hipHeight
		task.delay(0.05, function()
			if hum.Parent then hum.HipHeight = s.hipHeight end
		end)
		task.delay(0.2, function()
			if hum.Parent then hum.HipHeight = s.hipHeight end
		end)

		workspace.CurrentCamera.CameraSubject = hum
	end
end

local function enable()
	if state then return false end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Health <= 0 then return false end

	local startCFrame = root.CFrame

	local wasArchivable = char.Archivable
	char.Archivable = true
	local clone = char:Clone()
	char.Archivable = wasArchivable

	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("Tool") or d:IsA("BodyMover") then
			d:Destroy()
		end
	end
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Transparency = (d.Name == "HumanoidRootPart") and 1 or 0.5
			d.CanCollide = true
			d.Anchored = false
		elseif d:IsA("Decal") then
			d.Transparency = 0.5
		end
	end

	local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
	local cloneHum = clone:FindFirstChildOfClass("Humanoid")
	if not cloneRoot or not cloneHum then
		clone:Destroy()
		return false
	end

	cloneHum.PlatformStand = false
	cloneHum.AutoRotate = true
	clone.Parent = workspace
	cloneRoot.CFrame = startCFrame
	cloneRoot.AssemblyLinearVelocity = Vector3.zero
	cloneHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	local animator = cloneHum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = cloneHum
	end

	local tracks = {
		idle = loadTrack(animator, ANIM_IDS.idle, true),
		walk = loadTrack(animator, ANIM_IDS.walk, true),
		jump = loadTrack(animator, ANIM_IDS.jump, false),
		fall = loadTrack(animator, ANIM_IDS.fall, true),
	}

	state = {
		char = char,
		hum = hum,
		root = root,
		clone = clone,
		cloneHum = cloneHum,
		tracks = tracks,
		connections = {},
		saved = {},
		walkSpeed = hum.WalkSpeed,
		jumpPower = hum.JumpPower,
		hipHeight = hum.HipHeight,
		current = nil,
	}

	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then
			state.saved[d] = { Transparency = d.Transparency, CanCollide = d.CanCollide }
			d.Transparency = 1
			d.CanCollide = false
		elseif d:IsA("Decal") then
			state.saved[d] = { Transparency = d.Transparency }
			d.Transparency = 1
		end
	end

	local hiddenPosition = startCFrame.Position + Vector3.new(0, -500, 0)
	local hiddenCFrame = CFrame.new(hiddenPosition) * CFrame.Angles(math.pi, 0, 0)
	state.hiddenCFrame = hiddenCFrame
	root.CFrame = hiddenCFrame
	root.AssemblyLinearVelocity = Vector3.zero
	hum.PlatformStand = true
	hum.WalkSpeed = 0
	hum.JumpPower = 0

	table.insert(state.connections, RunService.Heartbeat:Connect(function()
		if not state or state.root ~= root or not root.Parent then return end
		if root.CFrame.Position ~= state.hiddenCFrame.Position or root.AssemblyLinearVelocity.Magnitude > 0.01 then
			root.CFrame = state.hiddenCFrame
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
	end))

	workspace.CurrentCamera.CameraSubject = cloneHum

	_G.InvisibilityClone = clone
	_G.InvisibilityEnabled = true

	local tool = char:FindFirstChildOfClass("Tool")
	if tool then attachTool(tool) end

	table.insert(state.connections, char.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			task.defer(attachTool, child)
		end
	end))

	table.insert(state.connections, hum.Died:Connect(function()
		cleanup(false)
		if Toggle then
			busy = true
			Toggle:Set(false)
			busy = false
		end
	end))

	table.insert(state.connections, RunService.RenderStepped:Connect(function()
		local s = state
		if not s then return end

		if not s.clone.Parent or s.cloneHum.Health <= 0 then
			cleanup(true)
			return
		end

		local flying = _G.CoolStudioFlying == true

		if not flying then
			s.cloneHum:Move(s.hum.MoveDirection, false)
			s.cloneHum.Jump = UIS:IsKeyDown(Enum.KeyCode.Space) or s.hum.Jump
		end

		local want = "idle"
		local floor = s.cloneHum.FloorMaterial
		if flying then
			want = "idle"
		elseif floor == Enum.Material.Air then
			want = (s.clone.HumanoidRootPart.AssemblyLinearVelocity.Y > 1) and "jump" or "fall"
		elseif s.cloneHum.MoveDirection.Magnitude > 0.1 then
			want = "walk"
		end

		if want ~= s.current then
			if s.current then s.tracks[s.current]:Stop(0.1) end
			s.tracks[want]:Play(0.1)
			s.current = want
		end
	end))

	return true
end

local function disable()
	cleanup(true)
end

Toggle = Tab:CreateToggle({
	Name = "Invisibility",
	CurrentValue = false,
	Callback = function(value)
		if busy then return end
		if value then
			if not enable() then
				busy = true
				Toggle:Set(false)
				busy = false
			end
		else
			disable()
		end
	end,
})

Tab:CreateKeybind({
	Name = "Invisibility Keybind",
	CurrentKeybind = "X",
	HoldToInteract = false,
	Callback = function()
		busy = true
		if state then
			disable()
			Toggle:Set(false)
		elseif enable() then
			Toggle:Set(true)
		end
		busy = false
	end,
})

local esp = {
	enabled = false,
	normalColor = Color3.fromRGB(180, 0, 255),
	invisColor = Color3.fromRGB(255, 170, 0),
	objects = {},
	folder = nil,
	conn = nil,
}

local function isInvisUser(root)
	return root.CFrame.UpVector.Y < -0.95
end

local function createEsp(plr)
	local ghost = Instance.new("Part")
	ghost.Name = "Ghost_" .. plr.Name
	ghost.Anchored = true
	ghost.CanCollide = false
	ghost.CanQuery = false
	ghost.CanTouch = false
	ghost.Transparency = 1
	ghost.Size = Vector3.new(4, 5, 2)
	ghost.Parent = esp.folder

	local highlight = Instance.new("Highlight")
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillTransparency = 0.7
	highlight.OutlineTransparency = 0
	highlight.Enabled = false
	highlight.Parent = esp.folder

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 200, 0, 40)
	billboard.StudsOffset = Vector3.new(0, 3.5, 0)
	billboard.AlwaysOnTop = true
	billboard.Enabled = false
	billboard.Parent = esp.folder

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.TextStrokeTransparency = 0
	label.Parent = billboard

	local obj = { ghost = ghost, highlight = highlight, billboard = billboard, label = label }
	esp.objects[plr] = obj
	return obj
end

local function hideEsp(obj)
	obj.highlight.Enabled = false
	obj.billboard.Enabled = false
	obj.highlight.Adornee = nil
	obj.billboard.Adornee = nil
end

local function removeEsp(plr)
	local obj = esp.objects[plr]
	if not obj then return end
	esp.objects[plr] = nil
	obj.ghost:Destroy()
	obj.highlight:Destroy()
	obj.billboard:Destroy()
end

local function updateEsp()
	local cam = workspace.CurrentCamera
	if not cam then return end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local obj = esp.objects[plr] or createEsp(plr)
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")

			if not root then
				hideEsp(obj)
			else
				local invis = isInvisUser(root)
				local color = invis and esp.invisColor or esp.normalColor
				local pos

				if invis then
					pos = root.Position + Vector3.new(0, 80, 0)
					obj.ghost.CFrame = CFrame.new(pos)
					obj.highlight.Adornee = obj.ghost
					obj.billboard.Adornee = obj.ghost
				else
					pos = root.Position
					obj.highlight.Adornee = char
					obj.billboard.Adornee = char:FindFirstChild("Head") or root
				end

				obj.highlight.FillColor = color
				obj.highlight.OutlineColor = color
				obj.label.TextColor3 = color
				obj.label.Text = (invis and "[INVIS] " or "") .. plr.Name .. "\n" .. math.floor((cam.CFrame.Position - pos).Magnitude) .. " studs"
				obj.highlight.Enabled = true
				obj.billboard.Enabled = true
			end
		end
	end
end

local function setEsp(on)
	if on == esp.enabled then return end
	esp.enabled = on

	if on then
		esp.folder = Instance.new("Folder")
		esp.folder.Name = "CoolStudiosESP"
		esp.folder.Parent = workspace
		esp.conn = RunService.RenderStepped:Connect(updateEsp)
	else
		if esp.conn then
			esp.conn:Disconnect()
			esp.conn = nil
		end
		for plr in pairs(esp.objects) do
			removeEsp(plr)
		end
		if esp.folder then
			esp.folder:Destroy()
			esp.folder = nil
		end
	end
end

local playerRemovingConn = Players.PlayerRemoving:Connect(removeEsp)

Tab:CreateToggle({
	Name = "ESP (Namen)",
	CurrentValue = false,
	Callback = function(value)
		setEsp(value)
	end,
})

Tab:CreateColorPicker({
	Name = "Farbe: Spieler",
	Color = esp.normalColor,
	Callback = function(color)
		esp.normalColor = color
	end,
})

Tab:CreateColorPicker({
	Name = "Farbe: Invis-Spieler",
	Color = esp.invisColor,
	Callback = function(color)
		esp.invisColor = color
	end,
})

local charRemovingConn = LocalPlayer.CharacterRemoving:Connect(function()
	cleanup(false)
	if Toggle then
		busy = true
		Toggle:Set(false)
		busy = false
	end
end)

local MiscTab = Window:CreateTab("Misc")

MiscTab:CreateButton({
	Name = "Unload",
	Callback = function()
		busy = true
		cleanup(true)
		setEsp(false)
		playerRemovingConn:Disconnect()
		charRemovingConn:Disconnect()
		_G.InvisibilityEnabled = nil
		_G.InvisibilityClone = nil
		Rayfield:Destroy()
	end,
})