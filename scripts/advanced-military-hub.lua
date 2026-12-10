local ok, err = pcall(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	repeat
		task.wait()
	until game.Players.LocalPlayer

	local S = {
		Players = game:GetService("Players"),
		RunService = game:GetService("RunService"),
		UIS = game:GetService("UserInputService"),
		Tween = game:GetService("TweenService"),
		Lighting = game:GetService("Lighting"),
		Teleport = game:GetService("TeleportService"),
		VirtualUser = game:GetService("VirtualUser"),
		GuiService = game:GetService("GuiService"),
		RS = game:GetService("ReplicatedStorage"),
		HS = game:GetService("HttpService"),
		Collection = game:GetService("CollectionService"),
	}

	local LocalPlayer = S.Players.LocalPlayer
	local Camera = workspace.CurrentCamera
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

	local Log = { buffer = {} }
	function Log.write(level, msg)
		local line = string.format("%s | %s", level, tostring(msg))
		table.insert(Log.buffer, line)
		if #Log.buffer > 250 then
			table.remove(Log.buffer, 1)
		end
		print("[MilitaryHub] " .. line)
	end
	Log.info = function(m) Log.write("INFO", m) end
	Log.warn = function(m) Log.write("WARN", m) end
	Log.err = function(m) Log.write("ERR", m) end

	local function SafeCall(fn, ...)
		local packed = table.pack(pcall(fn, ...))
		if not packed[1] then
			Log.err(packed[2])
		end
		return table.unpack(packed, 2, packed.n)
	end

	local Connections = {}
	local function add(signal, handler)
		local conn = signal:Connect(function(...)
			SafeCall(handler, ...)
		end)
		table.insert(Connections, conn)
		return conn
	end

	local Scheduler = { jobs = {} }
	function Scheduler.add(name, interval, fn)
		table.insert(Scheduler.jobs, { name = name, interval = interval, fn = fn, last = 0 })
	end
	function Scheduler.clear()
		Scheduler.jobs = {}
	end

	add(S.RunService.Heartbeat, function()
		local now = os.clock()
		for _, job in ipairs(Scheduler.jobs) do
			if now - job.last >= job.interval then
				job.last = now
				SafeCall(job.fn, now)
			end
		end
	end)

	local function deepCopy(source)
		local copy = {}
		for key, value in pairs(source) do
			if type(value) == "table" then
				copy[key] = deepCopy(value)
			else
				copy[key] = value
			end
		end
		return copy
	end

	local function deepMerge(target, source)
		for key, value in pairs(source) do
			if type(value) == "table" and type(target[key]) == "table" then
				deepMerge(target[key], value)
			elseif target[key] ~= nil then
				target[key] = value
			end
		end
	end

	local function fmt(n)
		local s = tostring(math.floor(tonumber(n) or 0))
		local out = s:reverse():gsub("(%d%d%d)", "%1.")
		return out:reverse():gsub("^%.", "")
	end

	local function fmtTime(sec)
		sec = math.floor(sec)
		return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60)
	end

	local Defaults = {
		combat = {
			aimbot = false,
			silent = false,
			wallCheck = true,
			fov = 130,
			smooth = 3,
			prediction = 0.14,
			priority = "Distanz",
			teamCheck = false,
			killAura = false,
			auraRadius = 28,
		},
		autoKill = {
			enabled = false,
			tpDistance = 4,
			repath = 10,
			maxTime = 12,
			roundDelay = 0.4,
			returnAfter = false,
			spoof = true,
			priority = "Distanz",
			keepLoadout = true,
		},
		dodge = {
			enabled = false,
			radius = 7,
			distance = 9,
			scan = 80,
			cooldown = 0.2,
			minSpeed = 60,
			predict = true,
		},
		esp = {
			enabled = false,
			name = true,
			health = true,
			distance = true,
			weapon = true,
			box = true,
			tracer = false,
			outline = true,
			fill = true,
			chams = false,
			maxDistance = 600,
			color = Color3.fromRGB(255, 64, 64),
			friendColor = Color3.fromRGB(48, 230, 140),
			friendOnly = false,
		},
		farm = {
			autoCash = false,
			cashDelay = 1,
			autoPrompt = false,
			autoClaim = false,
			autoClaimDelay = 3,
			autoSell = false,
			autoSellDelay = 5,
			autoUpgrade = false,
			autoUpgradeDelay = 2,
			autoRebirth = false,
			autoRebirthDelay = 4,
			hideCharacter = true,
		},
		movement = {
			walkSpeed = 16,
			jumpPower = 50,
			noclip = false,
			infiniteJump = false,
			fly = false,
			flySpeed = 90,
			antiVoid = true,
			seatLock = false,
		},
		teleport = {
			clickTp = false,
			lastPosition = nil,
		},
		visuals = {
			fullbright = false,
			noFog = false,
			fpsBoost = false,
			removeGrass = false,
			removeDecals = false,
			fov = 70,
			fovEnabled = false,
			time = 14,
		},
		server = {
			autoRejoin = false,
			autoReconnect = false,
		},
		misc = {
			antiAfk = true,
			clickSounds = false,
			watchdog = true,
			autosave = true,
			notifyOnKill = false,
		},
		keys = {
			noclip = Enum.KeyCode.N,
			clickTp = Enum.KeyCode.T,
			autoKill = Enum.KeyCode.K,
			dodge = Enum.KeyCode.J,
			fly = Enum.KeyCode.F,
			toggleUi = Enum.KeyCode.RightShift,
		},
		flags = {},
	}

	local Settings = deepCopy(Defaults)
	local Friends = {}
	local State = { running = true, session = 0, spectate = nil }
	local Stats = { kills = 0, cash = 0, start = os.clock(), fps = 0 }

	local CONFIG_DIR = "MilitaryHub"
	local CONFIG_PATH = CONFIG_DIR .. "/config.json"

	local ConfigStore = {}
	function ConfigStore.save()
		if not writefile then
			return false
		end
		local encoded = SafeCall(function()
			return S.HS:JSONEncode(Settings)
		end)
		if not encoded then
			return false
		end
		if makefolder and not isfolder(CONFIG_DIR) then
			pcall(makefolder, CONFIG_DIR)
		end
		pcall(writefile, CONFIG_PATH, encoded)
		return true
	end
	function ConfigStore.load()
		if not isfile or not readfile then
			return false
		end
		if not isfile(CONFIG_PATH) then
			return false
		end
		local raw = readfile(CONFIG_PATH)
		local decoded = SafeCall(function()
			return S.HS:JSONDecode(raw)
		end)
		if type(decoded) ~= "table" then
			return false
		end
		deepMerge(Settings, decoded)
		for group, value in pairs(Settings.keys) do
			if type(value) == "string" then
				Settings.keys[group] = Enum.KeyCode[value] or Defaults.keys[group]
			end
		end
		return true
	end

	local Runtime = {}
	function Runtime.players(excludeLocal)
		local list = {}
		for _, player in ipairs(S.Players:GetPlayers()) do
			if player ~= LocalPlayer or not excludeLocal then
				table.insert(list, player)
			end
		end
		return list
	end
	function Runtime.isFriend(player)
		return Friends[player.Name] == true
	end
	function Runtime.valid(player)
		if not player or not player.Parent then
			return false
		end
		local char = player.Character
		if not char then
			return false
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		return hum ~= nil and root ~= nil and hum.Health > 0
	end
	function Runtime.head(player)
		local char = player.Character
		return char and char:FindFirstChild("Head")
	end
	function Runtime.root(player)
		local char = (player or LocalPlayer).Character
		return char and char:FindFirstChild("HumanoidRootPart")
	end
	function Runtime.humanoid(player)
		local char = (player or LocalPlayer).Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			return hum
		end
	end
	function Runtime.team(player)
		local char = player.Character
		return char and char:GetAttribute("Team") or nil
	end
	function Runtime.predicted(head, root, factor)
		if not head or not root or factor <= 0 then
			return head and head.Position
		end
		return head.Position + root.AssemblyLinearVelocity * factor
	end
	function Runtime.localTeam()
		local char = LocalPlayer.Character
		return char and char:GetAttribute("Team") or nil
	end

	local CharacterController = {}
	function CharacterController.get()
		return LocalPlayer.Character
	end
	function CharacterController.root()
		return Runtime.root(LocalPlayer)
	end
	function CharacterController.humanoid()
		return Runtime.humanoid(LocalPlayer)
	end
	function CharacterController.seated()
		local hum = CharacterController.humanoid()
		return hum ~= nil and hum.SeatPart ~= nil
	end
	function CharacterController.snap(cframe)
		local root = CharacterController.root()
		if not root then
			return false
		end
		root.CFrame = cframe
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		return true
	end
	function CharacterController.apply()
		local hum = CharacterController.humanoid()
		if not hum then
			return
		end
		hum.WalkSpeed = Settings.movement.walkSpeed
		hum.UseJumpPower = true
		hum.JumpPower = Settings.movement.jumpPower
	end

	local Discovery = {
		remotes = {},
		categories = {},
		weapons = {},
		bestWeapon = nil,
		fireTemplate = nil,
		killFeed = nil,
		pads = {},
		plots = nil,
	}

	local Patterns = {
		fire = { "fire", "shoot", "shot", "attack" },
		reload = { "reload" },
		cash = { "cash", "collect", "reward", "claimcash", "steal" },
		claim = { "claim", "buyplot", "own" },
		sell = { "sell", "cashout", "deposit" },
		buy = { "buy", "purchase", "upgrade", "unlock" },
		rebirth = { "rebirth", "prestige", "reset" },
		equip = { "equip", "weapon" },
	}

	local function matches(name, list)
		local lower = name:lower()
		for _, pattern in ipairs(list) do
			if lower:find(pattern, 1, true) then
				return true
			end
		end
		return false
	end

	function Discovery.scanRemotes()
		Discovery.remotes = {}
		Discovery.categories = {}
		local roots = { S.RS }
		for _, instance in ipairs(workspace:GetChildren()) do
			if instance:IsA("Folder") then
				table.insert(roots, instance)
			end
		end
		for _, root in ipairs(roots) do
			for _, obj in ipairs(root:GetDescendants()) do
				if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("UnreliableRemoteEvent") then
					table.insert(Discovery.remotes, obj)
					for category, list in pairs(Patterns) do
						if matches(obj.Name, list) then
							Discovery.categories[category] = Discovery.categories[category] or {}
							table.insert(Discovery.categories[category], obj)
						end
					end
					if obj.Name == "KillFeed" then
						Discovery.killFeed = obj
					end
				end
			end
		end
		Discovery.categories.fire = Discovery.categories.fire or {}
		Discovery.categories.reload = Discovery.categories.reload or {}
		Log.info(string.format("Remotes gescannt: %d | Kategorien: %d", #Discovery.remotes, (function()
			local count = 0
			for _ in pairs(Discovery.categories) do
				count = count + 1
			end
			return count
		end)()))
	end

	function Discovery.primary(category)
		local list = Discovery.categories[category]
		return list and list[1] or nil
	end

	function Discovery.scanWeapons()
		Discovery.weapons = {}
		Discovery.bestWeapon = nil
		local config = SafeCall(function()
			return require(S.RS:WaitForChild("WeaponConfig", 10))
		end)
		if type(config) ~= "table" or type(config.Weapons) ~= "table" then
			return
		end
		for name, data in pairs(config.Weapons) do
			if type(data) == "table" and not data.Melee then
				local damage = tonumber(data.Damage or data.Dmg or 10) or 10
				local cooldown = tonumber(data.Cooldown) or 0.5
				table.insert(Discovery.weapons, { name = name, data = data, dps = damage / math.max(cooldown, 0.05), cooldown = cooldown })
			end
		end
		table.sort(Discovery.weapons, function(a, b)
			return a.dps > b.dps
		end)
		if Discovery.weapons[1] then
			Discovery.bestWeapon = Discovery.weapons[1].name
		end
		Log.info(string.format("Waffen gescannt: %d | beste: %s", #Discovery.weapons, tostring(Discovery.bestWeapon)))
	end

	function Discovery.scanWorld()
		Discovery.plots = workspace:FindFirstChild("Plots")
		Discovery.pads = {}
		if not Discovery.plots then
			return
		end
		for _, descendant in ipairs(Discovery.plots:GetDescendants()) do
			if descendant:IsA("BasePart") and descendant:FindFirstChildWhichIsA("TouchTransmitter", true) then
				table.insert(Discovery.pads, descendant)
			end
		end
		Log.info(string.format("Pads gefunden: %d", #Discovery.pads))
	end

	function Discovery.weaponData(name)
		for _, entry in ipairs(Discovery.weapons) do
			if entry.name == name then
				return entry
			end
		end
		return nil
	end

	local WeaponService = {}
	function WeaponService.equipped()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		for _, child in ipairs(char:GetChildren()) do
			if child:IsA("Tool") then
				return child
			end
		end
		for _, child in ipairs(LocalPlayer:WaitForChild("Backpack"):GetChildren()) do
			if child:IsA("Tool") then
				if Discovery.weaponData(child.Name) or Discovery.bestWeapon then
					SafeCall(function()
						child.Parent = char
					end)
					return child
				end
			end
		end
		return nil
	end

	function WeaponService.active()
		local current = WeaponService.equipped()
		if current and current.Parent == LocalPlayer.Character then
			return current
		end
		if not Settings.autoKill.keepLoadout then
			return current
		end
		local target = Settings.flags.preferredWeapon or Discovery.bestWeapon
		if not target then
			return current
		end
		for _, child in ipairs(LocalPlayer:WaitForChild("Backpack"):GetChildren()) do
			if child:IsA("Tool") and child.Name == target then
				SafeCall(function()
					child.Parent = LocalPlayer.Character
				end)
				return child
			end
		end
		return current
	end

	function WeaponService.cooldown(tool)
		local data = tool and Discovery.weaponData(tool.Name)
		if data then
			return data.cooldown
		end
		return 0.1
	end

	local function remoteFire()
		return Discovery.primary("fire")
	end

	local function buildArgs(target, tool)
		local head = Runtime.head(target)
		if not head then
			return nil
		end
		local root = Runtime.root(target)
		local aimPos = Runtime.predicted(head, root, Settings.combat.prediction)
		local template = Discovery.fireTemplate
		local weaponName = tool and tool.Name or Settings.flags.preferredWeapon or "Sniper"
		if template and template.n and template.n > 0 then
			local args = {}
			for index = 1, template.n do
				local value = template[index]
				local valueType = typeof(value)
				if valueType == "Vector3" then
					args[index] = aimPos
				elseif valueType == "CFrame" then
					args[index] = CFrame.new(aimPos)
				elseif valueType == "Instance" then
					args[index] = Settings.autoKill.spoof and head or value
				elseif valueType == "string" then
					args[index] = value
				else
					args[index] = value
				end
			end
			return args
		end
		return { weaponName, aimPos, Settings.autoKill.spoof and head or (tool), aimPos }
	end

	local FireService = {}
	function FireService.fire(target)
		local remote = remoteFire()
		if not remote then
			return false
		end
		local tool = WeaponService.active()
		local args = buildArgs(target, tool)
		if not args then
			return false
		end
		SafeCall(function()
			remote:FireServer(table.unpack(args))
		end)
		return true
	end
	function FireService.fireRaw(name, position)
		local remote = remoteFire()
		if not remote then
			return false
		end
		SafeCall(function()
			remote:FireServer(name, position, nil, position)
		end)
		return true
	end

	local Combat = { target = nil }
	local AimCache = { last = 0 }

	local FovCircle
	local function ensureFovCircle()
		if FovCircle or not Drawing then
			return
		end
		SafeCall(function()
			FovCircle = Drawing.new("Circle")
			FovCircle.Thickness = 1
			FovCircle.NumSides = 72
			FovCircle.Filled = false
			FovCircle.Color = Color3.fromRGB(255, 255, 255)
			FovCircle.Transparency = 0.65
			FovCircle.Visible = false
		end)
	end
	ensureFovCircle()

	function Combat.los(player)
		if not Settings.combat.wallCheck then
			return true
		end
		local root = CharacterController.root()
		local head = Runtime.head(player)
		if not root or not head then
			return false
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { LocalPlayer.Character, player.Character }
		return workspace:Raycast(root.Position, head.Position - root.Position, params) == nil
	end

	function Combat.sort(list, origin)
		local priority = Settings.combat.priority
		table.sort(list, function(a, b)
			if priority == "Leben" then
				return a.health < b.health
			elseif priority == "Distanz" then
				return a.dist < b.dist
			end
			return a.dist < b.dist
		end)
		return list
	end

	function Combat.candidates(origin, useFov, ignoreWalls)
		local list = {}
		local mouse = S.UIS:GetMouseLocation()
		local walls = Settings.combat.wallCheck and not ignoreWalls
		for _, player in ipairs(Runtime.players(true)) do
			if Runtime.valid(player) then
				local friend = Runtime.isFriend(player)
				local include = not friend
				if Settings.combat.teamCheck and Runtime.team(player) == Runtime.localTeam() then
					include = false
				end
				if include then
					local head = Runtime.head(player)
					local root = Runtime.root(player)
					local dist = (root.Position - origin).Magnitude
					if dist <= Settings.esp.maxDistance then
						local pass = true
						if walls then
							pass = Combat.los(player)
						end
						if pass then
							local screen, onScreen = Camera:WorldToViewportPoint(head.Position)
							local screenDist = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
							if not useFov or (onScreen and screenDist <= Settings.combat.fov) then
								table.insert(list, { player = player, dist = dist, health = Runtime.humanoid(player).Health, screen = screenDist })
							end
						end
					end
				end
			end
		end
		return list
	end

	function Combat.nearest(radius, ignoreWalls)
		local root = CharacterController.root()
		if not root then
			return nil
		end
		local best, bestDist = nil, radius
		for _, player in ipairs(Runtime.players(true)) do
			if Runtime.valid(player) and not Runtime.isFriend(player) then
				local targetRoot = Runtime.root(player)
				local dist = (targetRoot.Position - root.Position).Magnitude
				if dist < bestDist then
					if ignoreWalls or Combat.los(player) then
						best, bestDist = player, dist
					end
				end
			end
		end
		return best
	end

	function Combat.focus(player)
		local head = Runtime.head(player)
		if not head then
			return
		end
		local root = Runtime.root(player)
		local pos = Runtime.predicted(head, root, Settings.combat.prediction)
		local alpha = 1 / math.max(Settings.combat.smooth, 1)
		Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, pos), math.clamp(alpha, 0.02, 1))
	end

	function Combat.tick()
		if not Settings.combat.aimbot then
			return
		end
		if not S.UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			return
		end
		if Settings.autoKill.enabled then
			return
		end
		local root = CharacterController.root()
		if not root then
			return
		end
		local list = Combat.sort(Combat.candidates(root.Position, true, false), root.Position)
		if list[1] then
			Combat.focus(list[1].player)
		end
	end

	local Silent = {}
	function Silent.apply(remote, ...)
		if not Settings.combat.silent or not Settings.combat.aimbot then
			return nil
		end
		if remote ~= remoteFire() then
			return nil
		end
		local root = CharacterController.root()
		if not root then
			return nil
		end
		local list = Combat.sort(Combat.candidates(root.Position, true, false), root.Position)
		local target = list[1] and list[1].player
		if not target then
			return nil
		end
		local head = Runtime.head(target)
		local tRoot = Runtime.root(target)
		if not head then
			return nil
		end
		local aimPos = Runtime.predicted(head, tRoot, Settings.combat.prediction)
		local packed = table.pack(...)
		for index = 1, packed.n do
			local value = packed[index]
			local valueType = typeof(value)
			if valueType == "Vector3" then
				packed[index] = aimPos
			elseif valueType == "Instance" and value:IsA("BasePart") then
				packed[index] = head
			elseif valueType == "CFrame" then
				packed[index] = CFrame.new(aimPos)
			end
		end
		return table.unpack(packed, 1, packed.n)
	end

	local KillAura = { last = 0 }
	function KillAura.tick()
		if not Settings.combat.killAura or Settings.autoKill.enabled then
			return
		end
		local tool = WeaponService.active()
		if not tool then
			return
		end
		local now = os.clock()
		if now - KillAura.last < WeaponService.cooldown(tool) then
			return
		end
		local target = Combat.nearest(Settings.combat.auraRadius, true)
		if not target then
			return
		end
		KillAura.last = now
		FireService.fire(target)
	end

	local function installHook()
		SafeCall(function()
			local original
			original = hookmetamethod(game, "__namecall", function(self, ...)
				local method = getnamecallmethod()
				if method == "FireServer" then
					local fire = remoteFire()
					if fire and self == fire then
						Discovery.fireTemplate = table.pack(...)
						local rewritten = Silent.apply(self, ...)
						if rewritten then
							return original(self, rewritten)
						end
					end
				end
				return original(self, ...)
			end)
		end)
	end

	local AutoKill = { aiming = nil, alive = false, session = 0, heartbeat = 0 }

	function AutoKill.tpBehind(player)
		local targetRoot = Runtime.root(player)
		if not targetRoot then
			return false
		end
		return CharacterController.snap(targetRoot.CFrame * CFrame.new(0, 0, Settings.autoKill.tpDistance))
	end

	function AutoKill.engage(player, session)
		if session ~= AutoKill.session then
			return false
		end
		if not Runtime.valid(player) then
			return false
		end
		local tool = WeaponService.active()
		if not tool then
			return false
		end

		AutoKill.tpBehind(player)
		AutoKill.aiming = Runtime.head(player)
		task.wait(0.1)

		local cooldown = WeaponService.cooldown(tool)
		local deadline = os.clock() + Settings.autoKill.maxTime
		local lastPath = os.clock()

		while Settings.autoKill.enabled and session == AutoKill.session and os.clock() < deadline do
			AutoKill.heartbeat = os.clock()
			if not Runtime.valid(player) then
				break
			end
			if not tool.Parent then
				tool = WeaponService.active()
				if not tool then
					break
				end
				cooldown = WeaponService.cooldown(tool)
			end

			local head = Runtime.head(player)
			local targetRoot = Runtime.root(player)
			local ownRoot = CharacterController.root()
			if not head or not targetRoot or not ownRoot then
				break
			end

			AutoKill.aiming = head

			if os.clock() - lastPath >= 0.35 and (targetRoot.Position - ownRoot.Position).Magnitude > Settings.autoKill.repath then
				AutoKill.tpBehind(player)
				lastPath = os.clock()
				task.wait(0.08)
			end

			local ammo = tool:GetAttribute("Ammo")
			if ammo and ammo <= 0 then
				local reload = Discovery.primary("reload")
				if reload then
					SafeCall(function()
						reload:FireServer(tool.Name)
					end)
				end
				task.wait(math.max(cooldown, 0.25))
			else
				FireService.fire(player)
				task.wait(cooldown)
			end
		end

		AutoKill.aiming = nil
		return true
	end

	function AutoKill.pass(session)
		local root = CharacterController.root()
		if not root or not CharacterController.humanoid() then
			return 0
		end
		if not WeaponService.active() then
			return 0
		end

		local origin = root.CFrame
		local list = Combat.candidates(root.Position, false, true)
		local count = 0

		for _, entry in ipairs(list) do
			if not Settings.autoKill.enabled or session ~= AutoKill.session then
				break
			end
			if AutoKill.engage(entry.player, session) then
				count = count + 1
			end
		end

		if Settings.autoKill.returnAfter and session == AutoKill.session then
			CharacterController.snap(origin)
		end
		return count
	end

	function AutoKill.loop(session)
		AutoKill.alive = true
		while Settings.autoKill.enabled and session == AutoKill.session and State.running do
			AutoKill.heartbeat = os.clock()
			local packed = table.pack(pcall(AutoKill.pass, session))
			if not packed[1] then
				Log.warn("AutoKill: " .. tostring(packed[2]))
			elseif (packed[2] or 0) == 0 then
				task.wait(0.3)
			end
			if not Settings.autoKill.enabled or session ~= AutoKill.session then
				break
			end
			task.wait(Settings.autoKill.roundDelay)
		end
		AutoKill.aiming = nil
		AutoKill.alive = false
	end

	function AutoKill.start()
		if not Settings.autoKill.enabled then
			return
		end
		if AutoKill.alive then
			return
		end
		AutoKill.session = AutoKill.session + 1
		local session = AutoKill.session
		task.spawn(function()
			AutoKill.loop(session)
		end)
	end

	function AutoKill.set(state)
		Settings.autoKill.enabled = state
		AutoKill.session = AutoKill.session + 1
		AutoKill.aiming = nil
		if state then
			AutoKill.start()
		end
	end

	local Dodge = { bullets = {}, last = 0 }

	local function trackBullet(part)
		if not part:IsA("BasePart") or part.Anchored then
			return
		end
		local char = LocalPlayer.Character
		if char and part:IsDescendantOf(char) then
			return
		end
		local size = part.Size
		if math.max(size.X, size.Y, size.Z) > 5 then
			return
		end
		Dodge.bullets[part] = true
	end

	function Dodge.tick()
		if not Settings.dodge.enabled or CharacterController.seated() then
			return
		end
		local root = CharacterController.root()
		if not root or not CharacterController.humanoid() then
			return
		end
		if os.clock() - Dodge.last < Settings.dodge.cooldown then
			return
		end

		local origin = root.Position
		local look = root.CFrame.LookVector

		for part in pairs(Dodge.bullets) do
			if not part.Parent then
				Dodge.bullets[part] = nil
			else
				local velocity = part.AssemblyLinearVelocity
				local speed = velocity.Magnitude
				if speed >= Settings.dodge.minSpeed then
					local offset = origin - part.Position
					if offset.Magnitude <= Settings.dodge.scan then
						local eta = offset:Dot(velocity) / (speed * speed)
						if eta > 0 and eta < 0.75 then
							local miss = offset - velocity * eta
							if miss.Magnitude < Settings.dodge.radius then
								local axis = velocity.Unit:Cross(Vector3.y)
								if axis.Magnitude < 0.15 then
									axis = Vector3.x
								end
								axis = axis.Unit
								local side = miss:Dot(axis) > 0 and 1 or -1
								if math.abs(miss:Dot(axis)) < 0.5 then
									side = math.random() < 0.5 and -1 or 1
								end
								local goal = origin + axis * (side * Settings.dodge.distance)
								if Settings.dodge.predict then
									goal = goal + look * 0.6
								end
								goal = Vector3.new(goal.X, origin.Y, goal.Z)
								root.CFrame = CFrame.new(goal) * (root.CFrame - origin)
								root.AssemblyLinearVelocity = Vector3.zero
								Dodge.last = os.clock()
								Dodge.bullets[part] = nil
								break
							end
						end
					end
				end
			end
		end
	end

	local function clearBullets()
		table.clear(Dodge.bullets)
	end

	local Esp = { items = {} }

	local function drawing(kind)
		if not Drawing then
			return nil
		end
		local obj = SafeCall(function()
			return Drawing.new(kind)
		end)
		return obj
	end

	function Esp.create(player)
		local char = player.Character
		local head = char and char:FindFirstChild("Head")
		if not head then
			return
		end

		local highlight = Instance.new("Highlight")
		highlight.Name = "MH_Chams"
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.FillTransparency = Settings.esp.chams and 0.45 or 1
		highlight.OutlineTransparency = Settings.esp.outline and 0 or 1
		highlight.Adornee = char
		highlight.Parent = PlayerGui

		local billboard = Instance.new("BillboardGui")
		billboard.Name = "MH_Label"
		billboard.Size = UDim2.new(0, 190, 0, 46)
		billboard.StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0)
		billboard.AlwaysOnTop = true
		billboard.Parent = head

		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 12
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0.3
		label.Text = ""
		label.Parent = billboard

		local barBack = Instance.new("Frame")
		barBack.AnchorPoint = Vector2.new(0.5, 0)
		barBack.Position = UDim2.new(0.5, 0, 1, 0)
		barBack.Size = UDim2.new(0, 96, 0, 4)
		barBack.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
		barBack.BorderSizePixel = 0
		barBack.Parent = billboard

		local bar = Instance.new("Frame")
		bar.Size = UDim2.fromScale(1, 1)
		bar.BackgroundColor3 = Color3.fromRGB(60, 230, 120)
		bar.BorderSizePixel = 0
		bar.Parent = barBack

		Esp.items[player] = {
			char = char,
			highlight = highlight,
			billboard = billboard,
			label = label,
			bar = bar,
			box = drawing("Square"),
			tracer = drawing("Line"),
		}
	end

	function Esp.remove(player)
		local entry = Esp.items[player]
		if not entry then
			return
		end
		if entry.highlight then
			entry.highlight:Destroy()
		end
		if entry.billboard then
			entry.billboard:Destroy()
		end
		if entry.box then
			pcall(function()
				entry.box:Remove()
			end)
		end
		if entry.tracer then
			pcall(function()
				entry.tracer:Remove()
			end)
		end
		Esp.items[player] = nil
	end

	function Esp.clear()
		for player in pairs(Esp.items) do
			Esp.remove(player)
		end
	end

	function Esp.refresh(player)
		local entry = Esp.items[player]
		if not Runtime.valid(player) then
			if entry then
				Esp.remove(player)
			end
			return
		end
		if not entry or entry.char ~= player.Character or not entry.highlight.Parent then
			if entry then
				Esp.remove(player)
			end
			Esp.create(player)
			entry = Esp.items[player]
			if not entry then
				return
			end
		end

		local char = player.Character
		local head = char:FindFirstChild("Head")
		local root = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		local ownRoot = CharacterController.root()
		local friend = Runtime.isFriend(player)
		local color = friend and Settings.esp.friendColor or Settings.esp.color
		local dist = ownRoot and (root.Position - ownRoot.Position).Magnitude or 0

		entry.highlight.FillColor = color
		entry.highlight.OutlineColor = color
		entry.highlight.FillTransparency = Settings.esp.chams and 0.45 or 1
		entry.highlight.OutlineTransparency = Settings.esp.outline and 0 or 1

		local lines = {}
		if Settings.esp.name then
			table.insert(lines, player.DisplayName .. (friend and " [F]" or ""))
		end
		if Settings.esp.distance then
			table.insert(lines, string.format("%d studs", math.floor(dist)))
		end
		if Settings.esp.weapon then
			local tool = char:FindFirstChildOfClass("Tool")
			if tool then
				table.insert(lines, tool.Name)
			end
		end
		entry.label.Text = table.concat(lines, "\n")
		entry.label.TextColor3 = color

		if Settings.esp.health then
			entry.bar.Parent.Visible = true
			local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
			entry.bar.Size = UDim2.fromScale(ratio, 1)
			entry.bar.BackgroundColor3 = Color3.fromRGB(255 * (1 - ratio) + 40, 200 * ratio + 30, 70)
		else
			entry.bar.Parent.Visible = false
		end

		local topPos = head.Position + Vector3.new(0, 0.9, 0)
		local bottomPos = root.Position - Vector3.new(0, 2.4, 0)
		local top, topOn = Camera:WorldToViewportPoint(topPos)
		local bottom, bottomOn = Camera:WorldToViewportPoint(bottomPos)
		local height = math.abs(bottom.Y - top.Y)
		local width = height * 0.62

		if entry.box then
			if Settings.esp.box and topOn and bottomOn and dist <= Settings.esp.maxDistance then
				entry.box.Visible = true
				entry.box.Size = Vector2.new(width, height)
				entry.box.Position = Vector2.new(top.X - width / 2, top.Y)
				entry.box.Color = color
				entry.box.Thickness = 1
			else
				entry.box.Visible = false
			end
		end

		if entry.tracer then
			if Settings.esp.tracer and topOn then
				entry.tracer.Visible = true
				entry.tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
				entry.tracer.To = Vector2.new(top.X, top.Y)
				entry.tracer.Color = color
				entry.tracer.Thickness = 1
			else
				entry.tracer.Visible = false
			end
		end
	end

	function Esp.tick()
		if not Settings.esp.enabled then
			if next(Esp.items) then
				Esp.clear()
			end
			return
		end
		local ownRoot = CharacterController.root()
		for _, player in ipairs(Runtime.players(true)) do
			local show = Runtime.valid(player)
			if show and Settings.esp.friendOnly and not Runtime.isFriend(player) then
				show = false
			end
			if show and ownRoot and Settings.esp.friendOnly == false then
				show = true
			end
			if show then
				SafeCall(Esp.refresh, player)
			elseif Esp.items[player] then
				Esp.remove(player)
			end
		end
		for player in pairs(Esp.items) do
			if not player.Parent then
				Esp.remove(player)
			end
		end
	end

	local Visuals = { snapshot = nil, hidden = {} }

	function Visuals.capture()
		if Visuals.snapshot then
			return
		end
		local atmosphere = S.Lighting:FindFirstChildOfClass("Atmosphere")
		Visuals.snapshot = {
			Brightness = S.Lighting.Brightness,
			ClockTime = S.Lighting.ClockTime,
			Ambient = S.Lighting.Ambient,
			OutdoorAmbient = S.Lighting.OutdoorAmbient,
			GlobalShadows = S.Lighting.GlobalShadows,
			FogStart = S.Lighting.FogStart,
			FogEnd = S.Lighting.FogEnd,
			ExposureCompensation = S.Lighting.ExposureCompensation,
			EnvironmentDiffuseScale = S.Lighting.EnvironmentDiffuseScale,
			environmentDiffuse = atmosphere and atmosphere.Diffuse,
			environmentDensity = atmosphere and atmosphere.Density,
			environmentHaze = atmosphere and atmosphere.Haze,
			quality = S.Lighting.ShadowSoftness,
		}
	end

	function Visuals.restore()
		local snap = Visuals.snapshot
		if not snap then
			return
		end
		local atmosphere = S.Lighting:FindFirstChildOfClass("Atmosphere")
		S.Lighting.Brightness = snap.Brightness
		S.Lighting.ClockTime = snap.ClockTime
		S.Lighting.Ambient = snap.Ambient
		S.Lighting.OutdoorAmbient = snap.OutdoorAmbient
		S.Lighting.GlobalShadows = snap.GlobalShadows
		S.Lighting.FogStart = snap.FogStart
		S.Lighting.FogEnd = snap.FogEnd
		S.Lighting.ExposureCompensation = snap.ExposureCompensation
		S.Lighting.EnvironmentDiffuseScale = snap.EnvironmentDiffuseScale
		S.Lighting.ShadowSoftness = snap.quality
		if atmosphere then
			atmosphere.Diffuse = snap.environmentDiffuse
			atmosphere.Density = snap.environmentDensity
			atmosphere.Haze = snap.environmentHaze
		end
		Visuals.snapshot = nil
	end

	function Visuals.apply()
		local fullbright = Settings.visuals.fullbright
		local noFog = Settings.visuals.noFog
		if not fullbright and not noFog then
			Visuals.restore()
		else
			Visuals.capture()
			if fullbright then
				S.Lighting.Brightness = 3
				S.Lighting.ClockTime = Settings.visuals.time
				S.Lighting.Ambient = Color3.fromRGB(190, 190, 190)
				S.Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
				S.Lighting.GlobalShadows = false
				S.Lighting.ExposureCompensation = 0.4
				local atmosphere = S.Lighting:FindFirstChildOfClass("Atmosphere")
				if atmosphere then
					atmosphere.Density = 0
					atmosphere.Haze = 0
				end
			end
			if noFog then
				S.Lighting.FogStart = 1e5
				S.Lighting.FogEnd = 1e5
			end
		end
		if Settings.visuals.fovEnabled and Camera then
			Camera.FieldOfView = Settings.visuals.fov
		end
	end

	function Visuals.fpsBoost(state)
		if state then
			Visuals.capture()
			S.Lighting.GlobalShadows = false
			for _, descendant in ipairs(workspace:GetDescendants()) do
				if descendant:IsA("BasePart") and (descendant.Material == Enum.Material.Neon or descendant.Material == Enum.Material.Glass) then
					descendant.Material = Enum.Material.SmoothPlastic
				elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Smoke") or descendant:IsA("Fire") or descendant:IsA("Sparkles") then
					descendant.Enabled = false
					table.insert(Visuals.hidden, descendant)
				elseif descendant:IsA("Texture") or descendant:IsA("Decal") then
					if Settings.visuals.removeDecals then
						descendant.Transparency = 1
						table.insert(Visuals.hidden, descendant)
					end
				end
			end
		else
			for _, object in ipairs(Visuals.hidden) do
				if object and object.Parent then
					if object:IsA("Texture") or object:IsA("Decal") then
						object.Transparency = 0
					else
						object.Enabled = true
					end
				end
			end
			Visuals.hidden = {}
		end
	end

	function Visuals.grass(state)
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			terrain.Decoration = not state
		end
	end

	local Movement = { flyConnection = nil }

	function Movement.noclipStep()
		if not Settings.movement.noclip then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end

	function Movement.flyStep()
		if not Settings.movement.fly then
			return
		end
		local root = CharacterController.root()
		local hum = CharacterController.humanoid()
		if not root or not hum then
			return
		end
		hum.PlatformStand = true
		local dir = Vector3.zero
		local cf = Camera.CFrame
		if S.UIS:IsKeyDown(Enum.KeyCode.W) then
			dir += cf.LookVector
		end
		if S.UIS:IsKeyDown(Enum.KeyCode.S) then
			dir -= cf.LookVector
		end
		if S.UIS:IsKeyDown(Enum.KeyCode.A) then
			dir -= cf.RightVector
		end
		if S.UIS:IsKeyDown(Enum.KeyCode.D) then
			dir += cf.RightVector
		end
		if S.UIS:IsKeyDown(Enum.KeyCode.Space) then
			dir += Vector3.y
		end
		if S.UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
			dir -= Vector3.y
		end
		if dir.Magnitude > 0 then
			dir = dir.Unit
		end
		root.AssemblyLinearVelocity = dir * Settings.movement.flySpeed
	end

	function Movement.setFly(state)
		Settings.movement.fly = state
		local hum = CharacterController.humanoid()
		if not state and hum then
			hum.PlatformStand = false
		end
	end

	function Movement.antiVoid()
		if not Settings.movement.antiVoid then
			return
		end
		local root = CharacterController.root()
		if not root then
			return
		end
		if root.Position.Y < -60 then
			local pad = Discovery.pads[1]
			if pad then
				CharacterController.snap(pad.CFrame + Vector3.new(0, 4, 0))
			else
				CharacterController.snap(CFrame.new(0, 30, 0))
			end
		end
	end

	local Teleport = {}
	function Teleport.to(position)
		CharacterController.snap(CFrame.new(position))
	end
	function Teleport.toPlayer(player)
		local root = Runtime.root(player)
		if root then
			CharacterController.snap(root.CFrame * CFrame.new(0, 0, 4))
		end
	end
	function Teleport.behind(player)
		local root = Runtime.root(player)
		if root then
			CharacterController.snap(root.CFrame * CFrame.new(0, 0, Settings.autoKill.tpDistance))
		end
	end
	function Teleport.toPad()
		local pad = Discovery.pads[1]
		if pad then
			CharacterController.snap(pad.CFrame + Vector3.new(0, 3, 0))
		end
	end
	function Teleport.click()
		local mouse = S.UIS:GetMouseLocation()
		local ray = Camera:ViewportPointToRay(mouse.X, mouse.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { LocalPlayer.Character }
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
		if hit then
			local before = CharacterController.root()
			if before then
				Settings.teleport.lastPosition = before.CFrame
			end
			CharacterController.snap(CFrame.new(hit.Position + Vector3.new(0, 4, 0)))
		end
	end
	function Teleport.back()
		if Settings.teleport.lastPosition then
			CharacterController.snap(Settings.teleport.lastPosition)
		end
	end

	local Farm = { busy = false, lastCash = 0, lastClaim = 0, lastSell = 0, lastUpgrade = 0, lastRebirth = 0 }

	function Farm.sortPads()
		local root = CharacterController.root()
		if not root then
			return Discovery.pads
		end
		local origin = root.Position
		local sorted = table.clone(Discovery.pads)
		table.sort(sorted, function(a, b)
			return (a.Position - origin).Magnitude < (b.Position - origin).Magnitude
		end)
		return sorted
	end

	function Farm.collect()
		if Farm.busy then
			return
		end
		local char = LocalPlayer.Character
		local root = CharacterController.root()
		if not char or not root or not CharacterController.humanoid() then
			return
		end
		local pads = Farm.sortPads()
		local pad = pads[1]
		if not pad then
			return
		end

		Farm.busy = true
		local saved = {}
		if Settings.farm.hideCharacter then
			for _, descendant in ipairs(char:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					saved[descendant] = descendant.Transparency
					descendant.Transparency = 1
				end
			end
		end

		local origin = root.CFrame
		root.CFrame = pad.CFrame + Vector3.new(0, 2, 0)
		task.wait(0.25)

		for _ = 1, 2 do
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					SafeCall(function()
						firetouchinterest(part, pad, 0)
						firetouchinterest(part, pad, 1)
					end)
				end
			end
			local prompt = pad:FindFirstChildOfClass("ProximityPrompt") or (pad.Parent and pad.Parent:FindFirstChildOfClass("ProximityPrompt"))
			if prompt then
				SafeCall(fireproximityprompt, prompt)
			end
			task.wait(0.12)
		end

		local cashRemote = Discovery.primary("cash")
		if cashRemote then
			SafeCall(function()
				cashRemote:FireServer()
			end)
		end

		root.CFrame = origin
		root.AssemblyLinearVelocity = Vector3.zero
		Stats.cash = Stats.cash + 1

		for object, transparency in pairs(saved) do
			if object and object.Parent then
				object.Transparency = transparency
			end
		end
		Farm.busy = false
	end

	function Farm.prompts(filter)
		local list = {}
		for _, descendant in ipairs(workspace:GetDescendants()) do
			if descendant:IsA("ProximityPrompt") and descendant.Enabled then
				local parent = descendant.Parent
				local root = CharacterController.root()
				if parent and parent:IsA("BasePart") and root then
					if (parent.Position - root.Position).Magnitude <= descendant.MaxActivationDistance then
						if not filter or filter(descendant) then
							table.insert(list, descendant)
						end
					end
				end
			end
		end
		return list
	end

	function Farm.promptSpam()
		if CharacterController.seated() then
			return
		end
		for _, prompt in ipairs(Farm.prompts()) do
			SafeCall(fireproximityprompt, prompt)
		end
	end

	function Farm.claim()
		local prompts = Farm.prompts(function(prompt)
			return matches(prompt.ActionText .. prompt.ObjectText .. prompt.Parent.Name, Patterns.claim)
		end)
		for _, prompt in ipairs(prompts) do
			SafeCall(fireproximityprompt, prompt)
		end
		local remote = Discovery.primary("claim")
		if remote then
			SafeCall(function()
				remote:FireServer()
			end)
		end
	end

	function Farm.sell()
		local remote = Discovery.primary("sell")
		if remote then
			SafeCall(function()
				remote:FireServer()
			end)
		end
	end

	function Farm.upgrade()
		for _, prompt in ipairs(Farm.prompts()) do
			if matches(prompt.ActionText .. prompt.ObjectText, Patterns.buy) then
				SafeCall(fireproximityprompt, prompt)
			end
		end
		local remote = Discovery.primary("buy")
		if remote then
			SafeCall(function()
				remote:FireServer()
			end)
		end
	end

	function Farm.rebirth()
		local remote = Discovery.primary("rebirth")
		if remote then
			SafeCall(function()
				remote:FireServer()
			end)
		else
			for _, prompt in ipairs(Farm.prompts(function(prompt)
				return matches(prompt.ActionText .. prompt.ObjectText, Patterns.rebirth)
			end)) do
				SafeCall(fireproximityprompt, prompt)
			end
		end
	end

	function Farm.tick()
		local now = os.clock()
		if Settings.farm.autoCash and not Farm.busy and now - Farm.lastCash >= Settings.farm.cashDelay then
			Farm.lastCash = now
			if not CharacterController.seated() then
				task.spawn(Farm.collect)
			end
		end
		if Settings.farm.autoPrompt and now - Farm.lastCash >= 0.4 then
			Farm.promptSpam()
		end
		if Settings.farm.autoClaim and now - Farm.lastClaim >= Settings.farm.autoClaimDelay then
			Farm.lastClaim = now
			Farm.claim()
		end
		if Settings.farm.autoSell and now - Farm.lastSell >= Settings.farm.autoSellDelay then
			Farm.lastSell = now
			Farm.sell()
		end
		if Settings.farm.autoUpgrade and now - Farm.lastUpgrade >= Settings.farm.autoUpgradeDelay then
			Farm.lastUpgrade = now
			Farm.upgrade()
		end
		if Settings.farm.autoRebirth and now - Farm.lastRebirth >= Settings.farm.autoRebirthDelay then
			Farm.lastRebirth = now
			Farm.rebirth()
		end
	end

	local Server = {}
	function Server.rejoin()
		S.Teleport:Teleport(game.PlaceId, LocalPlayer)
	end
	function Server.hop()
		local body = SafeCall(function()
			return S.HS:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
		end)
		if type(body) ~= "table" or type(body.data) ~= "table" then
			Server.rejoin()
			return false
		end
		local best, bestCount = nil, math.huge
		for _, server in ipairs(body.data) do
			if server.playing < bestCount and server.id ~= game.JobId then
				best, bestCount = server.id, server.playing
			end
		end
		if not best then
			return false
		end
		S.Teleport:TeleportToPlaceInstance(game.PlaceId, best, LocalPlayer)
		return true
	end
	function Server.info()
		return string.format("JobId: %s | Spieler: %d | Ping: %d ms", game.JobId, #S.Players:GetPlayers(), math.floor(LocalPlayer:GetNetworkPing() * 1000))
	end

	local Misc = {}
	function Misc.setup()
		add(LocalPlayer.Idled, function()
			if Settings.misc.antiAfk then
				S.VirtualUser:CaptureController()
				S.VirtualUser:ClickButton2(Vector2.new(0, 0))
			end
		end)
		add(S.GuiService.ErrorMessageChanged, function(message)
			if Settings.server.autoRejoin and message and message ~= "" then
				task.wait(2)
				Server.rejoin()
			end
		end)
		add(LocalPlayer.OnTeleport, function(teleportState)
			if teleportState == Enum.TeleportState.Started and Settings.server.autoReconnect then
				Log.info("Teleport erkannt")
			end
		end)
		if Discovery.killFeed then
			add(Discovery.killFeed.OnClientEvent, function(payload)
				if type(payload) == "table" and payload.ku == LocalPlayer.UserId then
					Stats.kills = Stats.kills + 1
				end
			end)
		end
	end

	local HUD = {}
	function HUD.build()
		local gui = Instance.new("ScreenGui")
		gui.Name = "MilitaryHubHud"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 60
		gui.Parent = PlayerGui
		HUD.gui = gui

		local holder = Instance.new("Frame")
		holder.AnchorPoint = Vector2.new(0.5, 0)
		holder.Position = UDim2.new(0.5, 0, 0, 8)
		holder.Size = UDim2.fromOffset(260, 22)
		holder.BackgroundTransparency = 1
		holder.Parent = gui

		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.Padding = UDim.new(0, 10)
		layout.Parent = holder

		local info = Instance.new("TextLabel")
		info.Size = UDim2.fromOffset(200, 18)
		info.BackgroundTransparency = 1
		info.Font = Enum.Font.GothamMedium
		info.TextSize = 12
		info.TextColor3 = Color3.fromRGB(235, 240, 235)
		info.TextStrokeTransparency = 0.4
		info.Text = ""
		info.Parent = holder
		HUD.info = info
	end

	function HUD.tick()
		if not HUD.info then
			return
		end
		local active = {}
		if Settings.autoKill.enabled then
			table.insert(active, "KILL")
		end
		if Settings.dodge.enabled then
			table.insert(active, "DODGE")
		end
		if Settings.combat.aimbot then
			table.insert(active, "AIM")
		end
		if Settings.combat.killAura then
			table.insert(active, "AURA")
		end
		HUD.info.Text = string.format("%s  |  %d FPS  |  %d Kills  |  %s", #active > 0 and table.concat(active, " ") or "IDLE", math.floor(Stats.fps), Stats.kills, fmtTime(os.clock() - Stats.start))
	end

	function HUD.destroy()
		if HUD.gui then
			HUD.gui:Destroy()
			HUD.gui = nil
		end
	end

	local Watchdog = {}
	function Watchdog.tick()
		if not Settings.misc.watchdog then
			return
		end

		if Settings.autoKill.enabled and not AutoKill.alive and os.clock() - AutoKill.heartbeat > 1.5 then
			Log.warn("AutoKill hing, Neustart")
			AutoKill.start()
		end

		if Settings.movement.fly and not CharacterController.seated() then
			local hum = CharacterController.humanoid()
			if hum then
				hum.PlatformStand = true
			end
		elseif not Settings.movement.fly then
			local hum = CharacterController.humanoid()
			if hum and hum.PlatformStand and not CharacterController.seated() then
				hum.PlatformStand = false
			end
		end

		local hum = CharacterController.humanoid()
		if hum then
			if math.abs(hum.WalkSpeed - Settings.movement.walkSpeed) > 0.5 and not Settings.movement.fly then
				hum.WalkSpeed = Settings.movement.walkSpeed
			end
			if hum.JumpPower ~= Settings.movement.jumpPower and hum.UseJumpPower then
				hum.JumpPower = Settings.movement.jumpPower
			end
		end

		if Settings.movement.noclip then
			Movement.noclipStep()
		end

		if Settings.farm.autoCash and #Discovery.pads == 0 then
			Discovery.scanWorld()
		end
	end

	local function installCameraHook()
		add(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
			Camera = workspace.CurrentCamera
		end)
	end

	local function installCombatLock()
		S.RunService:BindToRenderStep("MH_KillLock", Enum.RenderPriority.Camera.Value + 8, function()
			local head = AutoKill.aiming
			if not head or not head.Parent then
				return
			end
			if Camera then
				Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
			end
		end)
	end

	SafeCall(Discovery.scanRemotes)
	SafeCall(Discovery.scanWeapons)
	SafeCall(Discovery.scanWorld)
	SafeCall(installHook)
	SafeCall(installCameraHook)
	SafeCall(installCombatLock)

	add(workspace.DescendantAdded, trackBullet)
	for _, descendant in ipairs(workspace:GetDescendants()) do
		trackBullet(descendant)
	end

	ConfigStore.load()

	local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

	local Window = Rayfield:CreateWindow({
		name = "Military Hub",
		subtitle = "v3 · by CoolStudios",
		theme = "amethyst",
		sidebarLayout = true,
		configuration = { autoSave = false, autoLoad = false },
	})

	task.wait(0.4)

	local function notify(title, content, duration)
		pcall(function()
			Window:Notify({ title = title, content = content, duration = duration or 3 })
		end)
	end

	local Tabs = {
		Main = Window:CreateTab({ name = "Main" }),
		Combat = Window:CreateTab({ name = "Combat" }),
		AutoKill = Window:CreateTab({ name = "Auto Kill" }),
		Dodge = Window:CreateTab({ name = "Bullet Dodge" }),
		Esp = Window:CreateTab({ name = "ESP" }),
		Farm = Window:CreateTab({ name = "Farm" }),
		Movement = Window:CreateTab({ name = "Movement" }),
		Teleport = Window:CreateTab({ name = "Teleport" }),
		Visuals = Window:CreateTab({ name = "Visuals" }),
		ServerT = Window:CreateTab({ name = "Server" }),
		MiscT = Window:CreateTab({ name = "Misc" }),
		SettingsT = Window:CreateTab({ name = "Settings" }),
	}

	local UI = {}

	function UI.toggle(tab, label, flag, group, key, cb)
		tab:CreateToggle({
			name = label,
			flag = flag,
			value = group[key],
			callback = function(value)
				group[key] = value
				if cb then
					SafeCall(cb, value)
				end
			end,
		})
	end

	function UI.slider(tab, label, flag, group, key, min, max, step, cb)
		tab:CreateSlider({
			name = label,
			flag = flag,
			range = { min, max },
			increment = step,
			value = group[key],
			callback = function(value)
				group[key] = value
				if cb then
					SafeCall(cb, value)
				end
			end,
		})
	end

	function UI.button(tab, label, cb)
		tab:CreateButton({
			name = label,
			callback = function()
				SafeCall(cb)
			end,
		})
	end

	function UI.input(tab, label, flag, placeholder, cb)
		tab:CreateInput({
			name = label,
			flag = flag,
			placeholder = placeholder,
			removeTextAfterFocusLost = false,
			callback = function(text)
				SafeCall(cb, text)
			end,
		})
	end

	function UI.dropdown(tab, label, flag, options, multi, cb)
		tab:CreateDropdown({
			name = label,
			flag = flag,
			options = options,
			multiSelect = multi or false,
			callback = function(selected)
				SafeCall(cb, selected)
			end,
		})
	end

	function UI.color(tab, label, flag, group, key, cb)
		tab:CreateColorPicker({
			name = label,
			flag = flag,
			value = group[key],
			callback = function(value)
				group[key] = value
				if cb then
					SafeCall(cb, value)
				end
			end,
		})
	end

	function UI.key(tab, label, group, key)
		tab:CreateInput({
			name = label,
			flag = "Key_" .. key,
			placeholder = tostring(group[key].Name),
			removeTextAfterFocusLost = false,
			callback = function(text)
				local code = Enum.KeyCode[text:upper():gsub("%s+", "")]
				if code then
					group[key] = code
					notify("Keybind", key .. " -> " .. code.Name)
				else
					notify("Keybind", "Ungültige Taste: " .. text)
				end
			end,
		})
	end

	local playerNames = function()
		local names = {}
		for _, player in ipairs(Runtime.players(true)) do
			table.insert(names, player.Name)
		end
		table.sort(names)
		return names
	end

	UI.button(Tabs.Main, "Bullet Dodge umschalten", function()
		Settings.dodge.enabled = not Settings.dodge.enabled
		notify("Dodge", Settings.dodge.enabled and "AN" or "AUS")
	end)

	UI.button(Tabs.Main, "Auto Kill umschalten", function()
		AutoKill.set(not Settings.autoKill.enabled)
		notify("Auto Kill", Settings.autoKill.enabled and "AN" or "AUS")
	end)

	UI.button(Tabs.Main, "Alles Combat aus", function()
		AutoKill.set(false)
		Settings.dodge.enabled = false
		Settings.combat.aimbot = false
		Settings.combat.silent = false
		Settings.combat.killAura = false
		notify("Combat", "alles gestoppt")
	end)

	UI.button(Tabs.Main, "Remotes / Waffen neu scannen", function()
		Discovery.scanRemotes()
		Discovery.scanWeapons()
		Discovery.scanWorld()
		notify("Scan", string.format("%d Remotes, %d Waffen, %d Pads", #Discovery.remotes, #Discovery.weapons, #Discovery.pads))
	end)

	UI.button(Tabs.Main, "Diagnose ausgeben", function()
		local fire = remoteFire()
		notify("Diagnose", string.format("Fire: %s | Reload: %s | Pads: %d | Waffe: %s", fire and fire:GetFullName() or "FEHLT", (Discovery.primary("reload") or {}).Name or "FEHLT", #Discovery.pads, Discovery.bestWeapon or "FEHLT"), 6)
		print(table.concat(Log.buffer, "\n"))
	end)

	UI.button(Tabs.Main, "Unload", function()
		State.running = false
		Settings.autoKill.enabled = false
		Settings.dodge.enabled = false
		Settings.combat.aimbot = false
		Settings.combat.killAura = false
		AutoKill.session = AutoKill.session + 1
		AutoKill.aiming = nil
		clearBullets()
		Esp.clear()
		Visuals.fpsBoost(false)
		Visuals.grass(false)
		Visuals.restore()
		Movement.setFly(false)
		if FovCircle then
			pcall(function()
				FovCircle:Remove()
			end)
			FovCircle = nil
		end
		HUD.destroy()
		pcall(function()
			S.RunService:UnbindFromRenderStep("MH_KillLock")
		end)
		for _, connection in ipairs(Connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		Connections = {}
		Scheduler.clear()
		pcall(function()
			Window:Unload()
		end)
		print("[MilitaryHub] entladen")
	end)

	UI.toggle(Tabs.Combat, "Aimbot (Rechtsklick)", "Aimbot", Settings.combat, "aimbot")
	UI.toggle(Tabs.Combat, "Silent Aim (überschreibt Schüsse)", "Silent", Settings.combat, "silent")
	UI.toggle(Tabs.Combat, "Wall Check", "AimWall", Settings.combat, "wallCheck")
	UI.toggle(Tabs.Combat, "Team Check", "AimTeam", Settings.combat, "teamCheck")
	UI.slider(Tabs.Combat, "FOV", "AimFov", Settings.combat, "fov", 40, 600, 5)
	UI.slider(Tabs.Combat, "Smoothness", "AimSmooth", Settings.combat, "smooth", 1, 15, 1)
	UI.slider(Tabs.Combat, "Prediction (Sekunden)", "AimPred", Settings.combat, "prediction", 0, 0.4, 0.01)
	UI.dropdown(Tabs.Combat, "Priorität", "AimPriority", { "Distanz", "Leben" }, false, function(selected)
		Settings.combat.priority = type(selected) == "table" and selected[1] or selected
	end)
	UI.toggle(Tabs.Combat, "Kill Aura", "KillAura", Settings.combat, "killAura")
	UI.slider(Tabs.Combat, "Kill Aura Radius", "AuraRadius", Settings.combat, "auraRadius", 8, 80, 1)

	local friendDropdown

	function friendDropdownRefresh()
		pcall(function()
			friendDropdown:Refresh(playerNames())
		end)
	end

	friendDropdown = Tabs.Combat:CreateDropdown({
		name = "Friendly",
		flag = "AimFriends",
		options = playerNames(),
		multiSelect = true,
		callback = function(selected)
			Friends = {}
			for _, name in ipairs(selected or {}) do
				Friends[name] = true
			end
		end,
	})

	UI.button(Tabs.Combat, "Friendly Liste aktualisieren", friendDropdownRefresh)
	UI.button(Tabs.Combat, "Friendly zurücksetzen", function()
		Friends = {}
		pcall(function()
			friendDropdown:Clear()
		end)
	end)

	UI.toggle(Tabs.AutoKill, "Auto Kill Loop", "AutoKill", Settings.autoKill, "enabled", function(value)
		AutoKill.set(value)
	end)
	UI.toggle(Tabs.AutoKill, "Nach Runde zurück", "AutoKillReturn", Settings.autoKill, "returnAfter")
	UI.toggle(Tabs.AutoKill, "Instance spoofen", "AutoKillSpoof", Settings.autoKill, "spoof")
	UI.toggle(Tabs.AutoKill, "Loadout halten", "AutoKillLoadout", Settings.autoKill, "keepLoadout")
	UI.slider(Tabs.AutoKill, "TP Distanz", "AutoKillTp", Settings.autoKill, "tpDistance", 1, 12, 0.5)
	UI.slider(Tabs.AutoKill, "Nachziehen ab", "AutoKillRepath", Settings.autoKill, "repath", 2, 45, 1)
	UI.slider(Tabs.AutoKill, "Max Zeit pro Ziel", "AutoKillMax", Settings.autoKill, "maxTime", 3, 30, 1)
	UI.slider(Tabs.AutoKill, "Runden-Pause", "AutoKillDelay", Settings.autoKill, "roundDelay", 0.1, 3, 0.1)
	UI.dropdown(Tabs.AutoKill, "Ziel-Priorität", "AutoKillPriority", { "Distanz", "Leben" }, false, function(selected)
		Settings.autoKill.priority = type(selected) == "table" and selected[1] or selected
	end)
	UI.button(Tabs.AutoKill, "Angriff testen (nächstes Ziel)", function()
		local target = Combat.nearest(500, true)
		if not target then
			notify("Auto Kill", "Kein Ziel")
			return
		end
		task.spawn(function()
			AutoKill.engage(target, AutoKill.session)
		end)
		notify("Auto Kill", "Angriff: " .. target.Name)
	end)
	UI.button(Tabs.AutoKill, "Fire-Format anzeigen", function()
		local template = Discovery.fireTemplate
		if not template then
			notify("Auto Kill", "Noch kein Fire-Call beobachtet")
			return
		end
		local parts = {}
		for index = 1, template.n do
			local value = template[index]
			local valueType = typeof(value)
			if valueType == "Instance" then
				parts[index] = value:GetFullName()
			elseif valueType == "Vector3" then
				parts[index] = string.format("V3(%.1f|%.1f|%.1f)", value.X, value.Y, value.Z)
			else
				parts[index] = tostring(value)
			end
		end
		notify("Auto Kill", table.concat(parts, " | "), 6)
		print("[MilitaryHub] Fire-Template:", table.concat(parts, " | "))
	end)

	UI.toggle(Tabs.Dodge, "Bullet Dodge", "Dodge", Settings.dodge, "enabled", function(value)
		if not value then
			clearBullets()
		end
	end)
	UI.slider(Tabs.Dodge, "Trefferradius", "DodgeRadius", Settings.dodge, "radius", 3, 22, 0.5)
	UI.slider(Tabs.Dodge, "Ausweichdistanz", "DodgeDistance", Settings.dodge, "distance", 3, 28, 0.5)
	UI.slider(Tabs.Dodge, "Scan-Radius", "DodgeScan", Settings.dodge, "scan", 20, 180, 5)
	UI.slider(Tabs.Dodge, "Cooldown", "DodgeCooldown", Settings.dodge, "cooldown", 0.1, 1, 0.02)
	UI.slider(Tabs.Dodge, "Min Geschwindigkeit", "DodgeSpeed", Settings.dodge, "minSpeed", 25, 350, 5)
	UI.toggle(Tabs.Dodge, "Vorwärtsdrift beim Dodge", "DodgePredict", Settings.dodge, "predict")

	UI.toggle(Tabs.Esp, "ESP aktiv", "Esp", Settings.esp, "enabled")
	UI.toggle(Tabs.Esp, "Name", "EspName", Settings.esp, "name")
	UI.toggle(Tabs.Esp, "Health-Bar", "EspHealth", Settings.esp, "health")
	UI.toggle(Tabs.Esp, "Distanz", "EspDist", Settings.esp, "distance")
	UI.toggle(Tabs.Esp, "Waffe", "EspWeapon", Settings.esp, "weapon")
	UI.toggle(Tabs.Esp, "Box", "EspBox", Settings.esp, "box")
	UI.toggle(Tabs.Esp, "Tracer", "EspTracer", Settings.esp, "tracer")
	UI.toggle(Tabs.Esp, "Outline", "EspOutline", Settings.esp, "outline")
	UI.toggle(Tabs.Esp, "Chams (Fill)", "EspFill", Settings.esp, "chams")
	UI.toggle(Tabs.Esp, "Nur Freunde", "EspFriends", Settings.esp, "friendOnly")
	UI.slider(Tabs.Esp, "Max Distanz", "EspMax", Settings.esp, "maxDistance", 60, 2000, 20)
	UI.color(Tabs.Esp, "Farbe", "EspColor", Settings.esp, "color")
	UI.color(Tabs.Esp, "Freund-Farbe", "EspFriendColor", Settings.esp, "friendColor")

	UI.toggle(Tabs.Farm, "Auto Cash", "AutoCash", Settings.farm, "autoCash")
	UI.slider(Tabs.Farm, "Cash Delay", "CashDelay", Settings.farm, "cashDelay", 0.4, 6, 0.1)
	UI.toggle(Tabs.Farm, "Auto Prompt (alles)", "AutoPrompt", Settings.farm, "autoPrompt")
	UI.toggle(Tabs.Farm, "Auto Claim", "AutoClaim", Settings.farm, "autoClaim")
	UI.slider(Tabs.Farm, "Claim Delay", "ClaimDelay", Settings.farm, "autoClaimDelay", 1, 20, 0.5)
	UI.toggle(Tabs.Farm, "Auto Sell", "AutoSell", Settings.farm, "autoSell")
	UI.slider(Tabs.Farm, "Sell Delay", "SellDelay", Settings.farm, "autoSellDelay", 1, 30, 0.5)
	UI.toggle(Tabs.Farm, "Auto Upgrade", "AutoUpgrade", Settings.farm, "autoUpgrade")
	UI.slider(Tabs.Farm, "Upgrade Delay", "UpgradeDelay", Settings.farm, "autoUpgradeDelay", 0.5, 20, 0.5)
	UI.toggle(Tabs.Farm, "Auto Rebirth", "AutoRebirth", Settings.farm, "autoRebirth")
	UI.slider(Tabs.Farm, "Rebirth Delay", "RebirthDelay", Settings.farm, "autoRebirthDelay", 1, 30, 0.5)
	UI.toggle(Tabs.Farm, "Charakter beim Sammeln unsichtbar", "FarmHide", Settings.farm, "hideCharacter")
	UI.button(Tabs.Farm, "Jetzt sammeln", function()
		task.spawn(Farm.collect)
	end)
	UI.button(Tabs.Farm, "Jetzt claimen", Farm.claim)
	UI.button(Tabs.Farm, "Jetzt verkaufen", Farm.sell)
	UI.button(Tabs.Farm, "Jetzt upgraden", Farm.upgrade)
	UI.button(Tabs.Farm, "Jetzt rebirth", Farm.rebirth)
	UI.button(Tabs.Farm, "Pads zählen", function()
		Discovery.scanWorld()
		notify("Farm", string.format("%d Interaktions-Pads", #Discovery.pads))
	end)

	UI.slider(Tabs.Movement, "WalkSpeed", "WalkSpeed", Settings.movement, "walkSpeed", 16, 500, 1, CharacterController.apply)
	UI.slider(Tabs.Movement, "JumpPower", "JumpPower", Settings.movement, "jumpPower", 50, 500, 1, CharacterController.apply)
	UI.toggle(Tabs.Movement, "Noclip", "Noclip", Settings.movement, "noclip")
	UI.toggle(Tabs.Movement, "Infinite Jump", "InfJump", Settings.movement, "infiniteJump")
	UI.toggle(Tabs.Movement, "Fly", "Fly", Settings.movement, "fly", function(value)
		Movement.setFly(value)
	end)
	UI.slider(Tabs.Movement, "Fly Speed", "FlySpeed", Settings.movement, "flySpeed", 20, 400, 5)
	UI.toggle(Tabs.Movement, "Anti-Void", "AntiVoid", Settings.movement, "antiVoid")
	UI.button(Tabs.Movement, "Movement zurücksetzen", function()
		Settings.movement.walkSpeed = Defaults.movement.walkSpeed
		Settings.movement.jumpPower = Defaults.movement.jumpPower
		Settings.movement.fly = false
		CharacterController.apply()
		Movement.setFly(false)
		notify("Movement", "zurückgesetzt")
	end)

	local teleportDropdown

	teleportDropdown = Tabs.Teleport:CreateDropdown({
		name = "Spieler",
		flag = "TeleportPlayer",
		options = playerNames(),
		multiSelect = false,
		callback = function() end,
	})

	UI.button(Tabs.Teleport, "Spielerliste aktualisieren", function()
		pcall(function()
			teleportDropdown:Refresh(playerNames())
		end)
	end)
	UI.button(Tabs.Teleport, "Zu Spieler", function()
		local selected = SafeCall(function()
			return teleportDropdown:GetValue()
		end)
		local name = type(selected) == "table" and selected[1] or selected
		local player = name and S.Players:FindFirstChild(name)
		if player then
			Teleport.toPlayer(player)
		end
	end)
	UI.button(Tabs.Teleport, "Hinter Spieler", function()
		local selected = SafeCall(function()
			return teleportDropdown:GetValue()
		end)
		local name = type(selected) == "table" and selected[1] or selected
		local player = name and S.Players:FindFirstChild(name)
		if player then
			Teleport.behind(player)
		end
	end)
	UI.button(Tabs.Teleport, "Zum nächsten Pad", Teleport.toPad)
	UI.button(Tabs.Teleport, "Zurück zur letzten Position", Teleport.back)
	UI.toggle(Tabs.Teleport, "Click-TP", "ClickTp", Settings.teleport, "clickTp")

	local waypoints = {}

	UI.input(Tabs.Teleport, "Waypoint speichern (Name)", "WaypointSave", "z.B. base", function(text)
		local root = CharacterController.root()
		if root and text ~= "" then
			waypoints[text] = root.CFrame
			notify("Waypoint", "gespeichert: " .. text)
		end
	end)
	UI.input(Tabs.Teleport, "Waypoint anspringen (Name)", "WaypointGo", "z.B. base", function(text)
		local wp = waypoints[text]
		if wp then
			CharacterController.snap(wp)
		else
			notify("Waypoint", "nicht gefunden")
		end
	end)

	local spectateDropdown

	spectateDropdown = Tabs.Teleport:CreateDropdown({
		name = "Spectate",
		flag = "SpectatePlayer",
		options = playerNames(),
		multiSelect = false,
		callback = function() end,
	})

	UI.button(Tabs.Teleport, "Spectate starten", function()
		local selected = SafeCall(function()
			return spectateDropdown:GetValue()
		end)
		local name = type(selected) == "table" and selected[1] or selected
		local player = name and S.Players:FindFirstChild(name)
		local hum = player and Runtime.humanoid(player)
		if hum then
			State.spectate = player
			Camera.CameraSubject = hum
			notify("Spectate", player.DisplayName)
		end
	end)
	UI.button(Tabs.Teleport, "Spectate beenden", function()
		State.spectate = nil
		local hum = CharacterController.humanoid()
		if hum then
			Camera.CameraSubject = hum
		end
	end)

	UI.toggle(Tabs.Visuals, "Fullbright", "Fullbright", Settings.visuals, "fullbright", Visuals.apply)
	UI.toggle(Tabs.Visuals, "Nebel entfernen", "NoFog", Settings.visuals, "noFog", Visuals.apply)
	UI.toggle(Tabs.Visuals, "FPS Boost", "FpsBoost", Settings.visuals, "fpsBoost", Visuals.fpsBoost)
	UI.toggle(Tabs.Visuals, "Gras entfernen", "NoGrass", Settings.visuals, "removeGrass", Visuals.grass)
	UI.toggle(Tabs.Visuals, "Decals entfernen", "NoDecals", Settings.visuals, "removeDecals")
	UI.toggle(Tabs.Visuals, "Kamera FOV überschreiben", "FovEnabled", Settings.visuals, "fovEnabled", Visuals.apply)
	UI.slider(Tabs.Visuals, "FOV", "Fov", Settings.visuals, "fov", 40, 120, 1, Visuals.apply)
	UI.slider(Tabs.Visuals, "Tageszeit", "Time", Settings.visuals, "time", 0, 24, 0.5, Visuals.apply)
	UI.button(Tabs.Visuals, "Alles zurücksetzen", function()
		Settings.visuals.fullbright = false
		Settings.visuals.noFog = false
		Settings.visuals.fovEnabled = false
		Visuals.restore()
		notify("Visuals", "zurückgesetzt")
	end)

	UI.button(Tabs.ServerT, "Server-Info", function()
		notify("Server", Server.info(), 6)
	end)
	UI.button(Tabs.ServerT, "Rejoin", Server.rejoin)
	UI.button(Tabs.ServerT, "Serverhop (kleinster Server)", function()
		if Server.hop() then
			notify("Server", "hop gestartet")
		else
			notify("Server", "kein Server gefunden")
		end
	end)
	UI.button(Tabs.ServerT, "JobId kopieren", function()
		if setclipboard then
			setclipboard(game.JobId)
			notify("Server", "JobId kopiert")
		end
	end)
	UI.toggle(Tabs.ServerT, "Auto Rejoin bei Error", "AutoRejoin", Settings.server, "autoRejoin")
	UI.toggle(Tabs.ServerT, "Auto Reconnect", "AutoReconnect", Settings.server, "autoReconnect")

	UI.toggle(Tabs.MiscT, "Anti-AFK", "AntiAfk", Settings.misc, "antiAfk")
	UI.toggle(Tabs.MiscT, "Watchdog", "Watchdog", Settings.misc, "watchdog")
	UI.toggle(Tabs.MiscT, "Kill-Benachrichtigung", "KillNotify", Settings.misc, "notifyOnKill")
	UI.button(Tabs.MiscT, "Chat-Log in Konsole", function()
		print(table.concat(Log.buffer, "\n"))
		notify("Log", #Log.buffer .. " Zeilen ausgegeben")
	end)
	UI.button(Tabs.MiscT, "Alle Module stoppen", function()
		AutoKill.set(false)
		Settings.dodge.enabled = false
		Settings.combat.aimbot = false
		Settings.combat.killAura = false
		Settings.combat.silent = false
		Settings.esp.enabled = false
		Settings.farm.autoCash = false
		Settings.farm.autoSell = false
		Settings.farm.autoUpgrade = false
		Settings.farm.autoClaim = false
		Settings.farm.autoRebirth = false
		Settings.movement.fly = false
		notify("Misc", "alles gestoppt")
	end)

	UI.button(Tabs.SettingsT, "Config speichern", function()
		if ConfigStore.save() then
			notify("Config", "gespeichert")
		else
			notify("Config", "Executor unterstützt kein writefile")
		end
	end)
	UI.button(Tabs.SettingsT, "Config laden", function()
		if ConfigStore.load() then
			CharacterController.apply()
			Visuals.apply()
			notify("Config", "geladen")
		else
			notify("Config", "keine Config gefunden")
		end
	end)
	UI.button(Tabs.SettingsT, "Config löschen", function()
		if delfile and isfile and isfile(CONFIG_PATH) then
			pcall(delfile, CONFIG_PATH)
			notify("Config", "gelöscht")
		end
	end)
	UI.button(Tabs.SettingsT, "Statistik ausgeben", function()
		notify("Stats", string.format("Kills: %d | Sammelzyklen: %d | Laufzeit: %s", Stats.kills, Stats.cash, fmtTime(os.clock() - Stats.start)), 6)
	end)

	UI.key(Tabs.SettingsT, "Keybind: Noclip", Settings.keys, "noclip")
	UI.key(Tabs.SettingsT, "Keybind: Click-TP", Settings.keys, "clickTp")
	UI.key(Tabs.SettingsT, "Keybind: Auto Kill", Settings.keys, "autoKill")
	UI.key(Tabs.SettingsT, "Keybind: Dodge", Settings.keys, "dodge")
	UI.key(Tabs.SettingsT, "Keybind: Fly", Settings.keys, "fly")

	add(S.UIS.InputBegan, function(input, processed)
		if processed then
			return
		end
		local key = input.KeyCode
		if key == Settings.keys.noclip then
			Settings.movement.noclip = not Settings.movement.noclip
			notify("Movement", Settings.movement.noclip and "Noclip AN" or "Noclip AUS")
		elseif key == Settings.keys.clickTp then
			if Settings.teleport.clickTp then
				Teleport.click()
			end
		elseif key == Settings.keys.autoKill then
			AutoKill.set(not Settings.autoKill.enabled)
			notify("Auto Kill", Settings.autoKill.enabled and "AN" or "AUS")
		elseif key == Settings.keys.dodge then
			Settings.dodge.enabled = not Settings.dodge.enabled
			notify("Dodge", Settings.dodge.enabled and "AN" or "AUS")
		elseif key == Settings.keys.fly then
			Movement.setFly(not Settings.movement.fly)
			notify("Movement", Settings.movement.fly and "Fly AN" or "Fly AUS")
		end
	end)

	add(S.UIS.JumpRequest, function()
		if not Settings.movement.infiniteJump then
			return
		end
		local hum = CharacterController.humanoid()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end)

	add(LocalPlayer.CharacterAdded, function()
		AutoKill.aiming = nil
		clearBullets()
		Esp.clear()
		task.wait(0.6)
		CharacterController.apply()
		Visuals.apply()
		if Settings.autoKill.enabled then
			AutoKill.start()
		end
	end)

	add(LocalPlayer.CharacterRemoving, function()
		AutoKill.aiming = nil
		Esp.clear()
	end)

	add(S.Players.PlayerRemoving, function(player)
		Esp.remove(player)
		if State.spectate == player then
			State.spectate = nil
			local hum = CharacterController.humanoid()
			if hum then
				Camera.CameraSubject = hum
			end
		end
	end)

	add(S.Players.PlayerAdded, function()
		if friendDropdown then
			friendDropdownRefresh()
		end
	end)

	HUD.build()

	Scheduler.add("combat", 0, Combat.tick)
	Scheduler.add("aura", 0, KillAura.tick)
	Scheduler.add("dodge", 0, Dodge.tick)
	Scheduler.add("esp", 0, Esp.tick)
	Scheduler.add("farm", 0.15, Farm.tick)
	Scheduler.add("fly", 0, Movement.flyStep)
	Scheduler.add("void", 0.3, Movement.antiVoid)
	Scheduler.add("hud", 0.25, HUD.tick)
	Scheduler.add("watchdog", 0.4, Watchdog.tick)
	Scheduler.add("fov", 0, function()
		if FovCircle then
			local mouse = S.UIS:GetMouseLocation()
			FovCircle.Visible = Settings.combat.aimbot
			FovCircle.Position = Vector2.new(mouse.X, mouse.Y)
			FovCircle.Radius = Settings.combat.fov
			FovCircle.Color = Color3.fromRGB(255, 255, 255)
		end
	end)
	Scheduler.add("spectate", 0.2, function()
		if State.spectate then
			local hum = Runtime.humanoid(State.spectate)
			if hum then
				Camera.CameraSubject = hum
			else
				State.spectate = nil
			end
		end
	end)
	Scheduler.add("fps", 0.5, function()
		Stats.fps = Stats.fps * 0.6 + (1 / math.max(S.RunService.Heartbeat:Wait(), 0.001)) * 0.4
	end)
	Scheduler.add("autosave", 60, function()
		if Settings.misc.autosave then
			ConfigStore.save()
		end
	end)

	CharacterController.apply()
	Misc.setup()

	notify("Military Hub", string.format("v3 geladen · %d Remotes · %d Waffen · %d Pads", #Discovery.remotes, #Discovery.weapons, #Discovery.pads), 6)
	Log.info("Hub gestartet")
end)

if not ok then
	warn("[MilitaryHub] Startfehler: " .. tostring(err))
end