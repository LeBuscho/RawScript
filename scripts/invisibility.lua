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

_G.InvisibilityEnabled = false
_G.InvisibilityClone = nil
local cloneToolWeld = nil
local currentTool = nil
local renderConn = nil
local storedHipHeight = nil
local storedCFrame = nil
local invisConn = nil

local function deactivateInvisibility()
	local character = LocalPlayer.Character
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if cloneToolWeld then
		cloneToolWeld:Destroy()
		cloneToolWeld = nil
	end
	if currentTool and currentTool.Parent ~= character then
		currentTool.Parent = character
	end
	currentTool = nil
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	if invisConn then
		invisConn:Disconnect()
		invisConn = nil
	end
	local clone = _G.InvisibilityClone
	local cloneCFrame = nil
	if clone then
		local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
		if cloneRoot then
			cloneCFrame = cloneRoot.CFrame
		end
		clone:Destroy()
		_G.InvisibilityClone = nil
	end
	_G.InvisibilityEnabled = false
	if root then
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = cloneCFrame or root.CFrame
	end
	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = false
			desc.CanCollide = false
			desc.Transparency = 0
		elseif desc:IsA("Decal") then
			desc.Transparency = 0
		end
	end
	if humanoid then
		humanoid.PlatformStand = false
		humanoid.Sit = false
		humanoid.WalkSpeed = 16
		humanoid.JumpPower = 50
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		if storedHipHeight then
			humanoid.HipHeight = storedHipHeight
		end
		task.delay(0.05, function()
			if humanoid.Parent and storedHipHeight then
				humanoid.HipHeight = storedHipHeight
			end
		end)
		task.delay(0.2, function()
			if humanoid.Parent and storedHipHeight then
				humanoid.HipHeight = storedHipHeight
			end
		end)
		workspace.CurrentCamera.CameraSubject = humanoid
	end
	task.wait(0.04)
	if root then
		root.CFrame = cloneCFrame or root.CFrame
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

local function activateInvisibility()
	local character = LocalPlayer.Character
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then return end
	storedCFrame = root.CFrame
	storedHipHeight = humanoid.HipHeight
	character.Archivable = true
	local clone = character:Clone()
	character.Archivable = false
	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Transparency = 0.5
			desc.CanCollide = true
			desc.Anchored = false
		end
	end
	clone.Parent = workspace
	local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
	local cloneHumanoid = clone:FindFirstChildOfClass("Humanoid")
	cloneRoot.CFrame = storedCFrame
	cloneRoot.AssemblyLinearVelocity = Vector3.zero
	cloneHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	workspace.CurrentCamera.CameraSubject = cloneHumanoid
	local animator = cloneHumanoid:FindFirstChildOfClass("Animator")
	local anims = {
		{id = 913384386, looped = true},
		{id = 507766666, looped = true},
		{id = 507765000, looped = false},
		{id = 507765644, looped = false},
		{id = 507767968, looped = false},
		{id = 507767714, looped = true},
		{id = 507777826, looped = true},
	}
	for _, a in ipairs(anims) do
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://" .. a.id
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = a.looped
	end
	_G.InvisibilityClone = clone
	_G.InvisibilityEnabled = true
	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Transparency = 1
			desc.CanCollide = false
		elseif desc:IsA("Decal") then
			desc.Transparency = 1
		end
	end
	root.CFrame = storedCFrame * CFrame.new(0, -80, 0)
	root.AssemblyLinearVelocity = Vector3.zero
	root.Anchored = true
	humanoid.PlatformStand = true
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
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
	invisConn = clone.AncestryChanged:Connect(function(_, parent)
		if not parent then
			_G.InvisibilityClone = nil
			_G.InvisibilityEnabled = false
		end
	end)
end

local invisToggle = mainTab:CreateToggle({
	Name = "Invisibility",
	CurrentValue = false,
	Flag = "InvisibilityToggle",
	Callback = function(value)
		if value then
			if not _G.InvisibilityEnabled then
				activateInvisibility()
			end
		else
			if _G.InvisibilityEnabled then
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
		invisToggle:Set(not _G.InvisibilityEnabled)
	end,
})

local espEnabled = false
local espHighlights = {}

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

local function isClone(model)
	if not model:IsA("Model") then return false end
	if Players:GetPlayerFromCharacter(model) then return false end
	return model:FindFirstChildOfClass("Humanoid") ~= nil and model:FindFirstChild("HumanoidRootPart") ~= nil
end

local espConn = nil

local function startEsp()
	espConn = RunService.RenderStepped:Connect(function()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
				addHighlight(plr.Character, Color3.fromRGB(0, 170, 255))
			end
		end
		for _, model in ipairs(workspace:GetChildren()) do
			if isClone(model) then
				addHighlight(model, Color3.fromRGB(255, 0, 0))
			end
		end
	end)
	task.spawn(function()
		while espConn do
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
	if espConn then
		espConn:Disconnect()
		espConn = nil
	end
	for model in pairs(espHighlights) do
		removeHighlight(model)
	end
end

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
	_G.InvisibilityClone = nil
	_G.InvisibilityEnabled = false
	cloneToolWeld = nil
	currentTool = nil
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	if invisConn then
		invisConn:Disconnect()
		invisConn = nil
	end
	if _G.InvisToggleState then
	end
end)