local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local CONFIG_FILE = "CatboyAscension_config.json"

local ClickPower, PacketRemote

do
	local pr = ReplicatedStorage:FindFirstChild("PowerRemotes")
	ClickPower = pr and pr:FindFirstChild("ClickPower")

	local pk = ReplicatedStorage:FindFirstChild("Packet")
	PacketRemote = pk and pk:FindFirstChild("RemoteEvent")
end

local STATS = { clicks = 0, battles = 0, started = os.clock() }

local function notify(title, content, dur)
	pcall(function()
		Rayfield:Notify({ Title = title, Content = content, Duration = dur or 5, Image = 4483362458 })
	end)
end

local function ensureRemotes()
	if not ClickPower then
		notify("⚠️ Remote fehlt", "PowerRemotes.ClickPower nicht gefunden.", 6)
		return false
	end
	return true
end

local function sendClick(times)
	if not ClickPower then return end
	times = times or 1
	for _ = 1, times do
		pcall(function() ClickPower:FireServer() end)
	end
	STATS.clicks += times
end

local function tableToBuffer(bytes)
	local b = buffer.create(#bytes)
	for i = 1, #bytes do
		buffer.writeu8(b, i - 1, bytes[i])
	end
	return b
end

local function sendPayload(bytes, times)
	if not PacketRemote or #bytes == 0 then return end
	times = times or 1
	for _ = 1, times do
		pcall(function() PacketRemote:FireServer(tableToBuffer(bytes)) end)
	end
end

local function burst(fn, amount, label)
	task.spawn(function()
		local sent = 0
		while sent < amount do
			local step = math.min(250, amount - sent)
			fn(step)
			sent += step
			task.wait()
		end
		notify("✅ " .. label, amount .. " Pakete rausgeschickt.", 3)
	end)
end

local function char() return LP.Character end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end

local Window = Rayfield:CreateWindow({
	Name = "✦ CATBOY // ASCENSION ✦",
	LoadingTitle = "Catboy Ascension",
	LoadingSubtitle = "rawr :3 edition",
	Theme = "Amethyst",
	ToggleKeybind = Enum.KeyCode.RightShift,
	AutoShow = true,
})

local Tabs = {
	Click  = Window:CreateTab("Auto Click"),
	Battle = Window:CreateTab("Packet / Battle"),
	Move   = Window:CreateTab("Movement"),
	Look   = Window:CreateTab("Visuals"),
	Util   = Window:CreateTab("Utility"),
	Cfg    = Window:CreateTab("Config"),
}

notify("✦ Catboy Ascension", "Loaded. Auto-Click ist bereit.", 5)

Tabs.Click:CreateSection("Clicker")

local Interval = 0.02
local PerTick = 1

Tabs.Click:CreateToggle({
	Name = "Auto Click",
	CurrentValue = false,
	Flag = "AutoClick",
	Callback = function(v)
		if v then
			if not ensureRemotes() then
				Rayfield.Flags.AutoClick:Set(false)
				return
			end
			task.spawn(function()
				while Rayfield.Flags.AutoClick.Value do
					sendClick(PerTick)
					local w = Interval
					if Rayfield.Flags.Jitter.Value then
						w = w * (0.4 + math.random() * 1.2)
					end
					task.wait(math.max(w, 0.001))
				end
			end)
			notify("🖱️ Auto Click", "AN", 2)
		else
			notify("🖱️ Auto Click", "AUS", 2)
		end
	end,
})

Tabs.Click:CreateSlider({
	Name = "Intervall (Sekunden)",
	Range = { 0.005, 1 },
	Increment = 0.005,
	Suffix = "s",
	CurrentValue = 0.02,
	Flag = "Interval",
	Callback = function(v) Interval = v end,
})

Tabs.Click:CreateSlider({
	Name = "Clicks pro Tick",
	Range = { 1, 50 },
	Increment = 1,
	CurrentValue = 1,
	Flag = "PerTick",
	Callback = function(v) PerTick = v end,
})

Tabs.Click:CreateToggle({
	Name = "Jitter (menschlich wirken)",
	CurrentValue = false,
	Flag = "Jitter",
	Callback = function() end,
})

Tabs.Click:CreateSection("Bursts")

Tabs.Click:CreateButton({
	Name = "Burst: 1.000 Clicks",
	Callback = function() burst(sendClick, 1000, "Burst 1k") end,
})

Tabs.Click:CreateButton({
	Name = "Burst: 10.000 Clicks",
	Callback = function() burst(sendClick, 10000, "Burst 10k") end,
})

Tabs.Click:CreateButton({
	Name = "Burst: 100.000 Clicks",
	Callback = function() burst(sendClick, 100000, "Burst 100k") end,
})

local SnifferLabel
local lastPayload = nil
local snifferOn = false
local replaying = false
local oldNamecall

local BattleBytes = { 5 }

local function installSniffer()
	if snifferOn or not PacketRemote or not hookmetamethod then return end
	snifferOn = true
	oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
		local method = getnamecallmethod()
		if self == PacketRemote and method == "FireServer" and not checkcaller() then
			local args = { ... }
			if type(args[1]) == "buffer" then
				local len = math.min(buffer.len(args[1]), 64)
				local t = {}
				for i = 0, len - 1 do
					t[#t + 1] = buffer.readu8(args[1], i)
				end
				lastPayload = t
				if SnifferLabel then
					SnifferLabel:Set("Letztes Paket:  " .. table.concat(t, " ") .. "   @ " .. os.date("%H:%M:%S"))
				end
				if Rayfield.Flags.AutoReplay and Rayfield.Flags.AutoReplay.Value and not replaying then
					task.spawn(function()
						replaying = true
						task.wait(0.05)
						sendPayload(t)
						STATS.battles += 1
						replaying = false
					end)
				end
			end
		end
		return oldNamecall(self, ...)
	end)
	notify("📡 Sniffer", "Hook aktiv – spiele jetzt einen Battle.", 5)
end

local function removeSniffer()
	if not snifferOn then return end
	snifferOn = false
	pcall(function() unhookfunction(oldNamecall) end)
end

Tabs.Battle:CreateSection("Payload")

Tabs.Battle:CreateInput({
	Name = "Opcode-Bytes (Komma-getrennt)",
	Placeholder = "5",
	CurrentValue = "5",
	Flag = "PayloadInput",
	Callback = function(text)
		local out = {}
		for num in string.gmatch(text, "%-?%d+") do
			local n = tonumber(num)
			if n then
				n = math.clamp(math.floor(n), 0, 255)
				out[#out + 1] = n
			end
		end
		if #out > 0 then
			BattleBytes = out
		end
	end,
})

Tabs.Battle:CreateButton({
	Name = "Payload manuell senden",
	Callback = function()
		if not PacketRemote then
			notify("⚠️", "Packet.RemoteEvent nicht gefunden.", 5)
			return
		end
		sendPayload(BattleBytes)
		STATS.battles += 1
		notify("📤 Gesendet", "Bytes: " .. table.concat(BattleBytes, " "), 3)
	end,
})

Tabs.Battle:CreateSection("Auto Battle")

local BattleInterval = 0.4
local BattleBatch = 1

Tabs.Battle:CreateToggle({
	Name = "Auto Battle (Opcode 5)",
	CurrentValue = false,
	Flag = "AutoBattle",
	Callback = function(v)
		if v then
			if not PacketRemote then
				notify("⚠️", "Packet.RemoteEvent nicht gefunden.", 5)
				Rayfield.Flags.AutoBattle:Set(false)
				return
			end
			task.spawn(function()
				while Rayfield.Flags.AutoBattle.Value do
					sendPayload(BattleBytes, BattleBatch)
					STATS.battles += BattleBatch
					task.wait(BattleInterval)
				end
			end)
			notify("⚔️ Auto Battle", "AN", 2)
		else
			notify("⚔️ Auto Battle", "AUS", 2)
		end
	end,
})

Tabs.Battle:CreateSlider({
	Name = "Battle-Intervall",
	Range = { 0.05, 3 },
	Increment = 0.05,
	Suffix = "s",
	CurrentValue = 0.4,
	Flag = "BattleInterval",
	Callback = function(v) BattleInterval = v end,
})

Tabs.Battle:CreateSlider({
	Name = "Pakete pro Tick",
	Range = { 1, 10 },
	Increment = 1,
	CurrentValue = 1,
	Flag = "BattleBatch",
	Callback = function(v) BattleBatch = v end,
})

Tabs.Battle:CreateSection("Sniffer / Replay")

Tabs.Battle:CreateToggle({
	Name = "Sniffer installieren",
	CurrentValue = false,
	Flag = "Sniffer",
	Callback = function(v)
		if v then installSniffer() else removeSniffer() end
	end,
})

Tabs.Battle:CreateToggle({
	Name = "Echtes Paket automatisch spiegeln",
	CurrentValue = false,
	Flag = "AutoReplay",
	Callback = function(v)
		if v and not snifferOn then
			notify("📡", "Sniffer wird mitgestartet.", 3)
			pcall(function() Rayfield.Flags.Sniffer:Set(true) end)
		end
	end,
})

Tabs.Battle:CreateButton({
	Name = "Letztes Paket erneut senden",
	Callback = function()
		if not lastPayload then
			notify("📡", "Noch nichts aufgefangen.", 3)
			return
		end
		sendPayload(lastPayload)
		notify("♻️ Replay", table.concat(lastPayload, " "), 3)
	end,
})

Tabs.Battle:CreateButton({
	Name = "Letztes Paket in Input übernehmen",
	Callback = function()
		if not lastPayload then return end
		if Rayfield.Flags.PayloadInput then
			Rayfield.Flags.PayloadInput:Set(table.concat(lastPayload, ", "))
		end
		BattleBytes = table.clone(lastPayload)
		notify("📋", "Payload übernommen.", 3)
	end,
})

SnifferLabel = Tabs.Battle:CreateLabel("Letztes Paket:  —")

Tabs.Move:CreateSection("Speed")

local flying = false
local flyConn, flyBV, flyBG

Tabs.Move:CreateSlider({
	Name = "WalkSpeed",
	Range = { 16, 300 },
	Increment = 1,
	CurrentValue = 16,
	Flag = "WalkSpeed",
	Callback = function(v)
		local h = hum()
		if h then h.WalkSpeed = v end
	end,
})

Tabs.Move:CreateSlider({
	Name = "JumpPower",
	Range = { 50, 500 },
	Increment = 5,
	CurrentValue = 50,
	Flag = "JumpPower",
	Callback = function(v)
		local h = hum()
		if h then h.UseJumpPower = true; h.JumpPower = v end
	end,
})

Tabs.Move:CreateToggle({
	Name = "Infinite Jump",
	CurrentValue = false,
	Flag = "InfJump",
	Callback = function() end,
})

UIS.JumpRequest:Connect(function()
	if Rayfield.Flags.InfJump and Rayfield.Flags.InfJump.Value then
		local h = hum()
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

Tabs.Move:CreateSection("Fly")

Tabs.Move:CreateSlider({
	Name = "Fly-Speed",
	Range = { 20, 400 },
	Increment = 5,
	CurrentValue = 70,
	Flag = "FlySpeed",
	Callback = function() end,
})

local function stopFly()
	flying = false
	if flyConn then flyConn:Disconnect(); flyConn = nil end
	if flyBV then flyBV:Destroy(); flyBV = nil end
	if flyBG then flyBG:Destroy(); flyBG = nil end
end

Tabs.Move:CreateToggle({
	Name = "Fly (WASD / Space / L-Ctrl)",
	CurrentValue = false,
	Flag = "Fly",
	Callback = function(v)
		if not v then stopFly(); return end
		local root = hrp()
		if not root then notify("⚠️", "Kein Character.", 3); return end
		flying = true
		flyBV = Instance.new("BodyVelocity")
		flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		flyBV.Velocity = Vector3.zero
		flyBV.Parent = root
		flyBG = Instance.new("BodyGyro")
		flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		flyBG.P = 2500
		flyBG.Parent = root
		flyConn = RunService.RenderStepped:Connect(function()
			local cam = workspace.CurrentCamera
			if not flyBV or not flyBG or not cam then return end
			local dir = Vector3.zero
			if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
			local speed = Rayfield.Flags.FlySpeed and Rayfield.Flags.FlySpeed.Value or 70
			flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * speed or Vector3.zero
			flyBG.CFrame = cam.CFrame
		end)
	end,
})

Tabs.Move:CreateSection("Kollision")

local noclipConn

Tabs.Move:CreateToggle({
	Name = "Noclip",
	CurrentValue = false,
	Flag = "Noclip",
	Callback = function(v)
		if v then
			noclipConn = RunService.Stepped:Connect(function()
				local c = char()
				if not c then return end
				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") then p.CanCollide = false end
				end
			end)
		else
			if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
		end
	end,
})

local oldLighting = {}

Tabs.Look:CreateSection("Lighting")

Tabs.Look:CreateToggle({
	Name = "Fullbright",
	CurrentValue = false,
	Flag = "Fullbright",
	Callback = function(v)
		if v then
			oldLighting = {
				Brightness = Lighting.Brightness,
				ClockTime = Lighting.ClockTime,
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient,
				FogEnd = Lighting.FogEnd,
			}
			Lighting.Brightness = 2
			Lighting.ClockTime = 14
			Lighting.Ambient = Color3.fromRGB(180, 180, 180)
			Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
			Lighting.FogEnd = 100000
		else
			for k, val in pairs(oldLighting) do
				pcall(function() Lighting[k] = val end)
			end
		end
	end,
})

Tabs.Look:CreateSlider({
	Name = "FOV",
	Range = { 40, 120 },
	Increment = 1,
	CurrentValue = 70,
	Flag = "FOV",
	Callback = function(v)
		local cam = workspace.CurrentCamera
		if cam then cam.FieldOfView = v end
	end,
})

Tabs.Look:CreateSection("Performance")

local oldShadows, oldQuality

Tabs.Look:CreateToggle({
	Name = "FPS Boost",
	CurrentValue = false,
	Flag = "FPSBoost",
	Callback = function(v)
		if v then
			oldShadows = Lighting.GlobalShadows
			Lighting.GlobalShadows = false
			pcall(function()
				oldQuality = settings().Rendering.QualityLevel
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			end)
			for _, obj in ipairs(Lighting:GetChildren()) do
				if obj:IsA("PostEffect") or obj:IsA("Sky") then
					pcall(function() obj.Enabled = false end)
				end
			end
		else
			Lighting.GlobalShadows = oldShadows ~= nil and oldShadows or true
			pcall(function() settings().Rendering.QualityLevel = oldQuality or Enum.QualityLevel.Level08 end)
			for _, obj in ipairs(Lighting:GetChildren()) do
				if obj:IsA("PostEffect") then
					pcall(function() obj.Enabled = true end)
				end
			end
		end
	end,
})

local antiAfkOn = false
local uptimeLabel
local vu

Tabs.Util:CreateSection("Anti-AFK")

Tabs.Util:CreateToggle({
	Name = "Anti AFK",
	CurrentValue = false,
	Flag = "AntiAfk",
	Callback = function(v)
		antiAfkOn = v
		if not v then return end
		task.spawn(function()
			while antiAfkOn do
				pcall(function()
					vu = vu or LP:FindFirstChild("VirtualUser")
					vu:CaptureController()
					vu:ClickButton2(Vector2.new())
				end)
				task.wait(60)
			end
		end)
	end,
})

Tabs.Util:CreateSection("Server")

Tabs.Util:CreateButton({
	Name = "Rejoin",
	Callback = function()
		game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
	end,
})

Tabs.Util:CreateButton({
	Name = "Server Hop",
	Callback = function()
		task.spawn(function()
			local ok, list = pcall(function()
				return HttpService:JSONDecode(game:HttpGet(
					("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
				))
			end)
			if ok and list and list.data then
				for _, s in ipairs(list.data) do
					if s.playing < s.maxPlayers and s.id ~= game.JobId then
						pcall(function()
							game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, LP)
						end)
						return
					end
				end
			end
			notify("⚠️", "Kein freier Server gefunden.", 4)
		end)
	end,
})

Tabs.Util:CreateButton({
	Name = "Place ID kopieren",
	Callback = function()
		pcall(function() setclipboard(tostring(game.PlaceId)) end)
		notify("📋", tostring(game.PlaceId), 3)
	end,
})

Tabs.Util:CreateSection("Session")

uptimeLabel = Tabs.Util:CreateLabel("Uptime: 0s")

task.spawn(function()
	while Rayfield and task.wait(1) do
		pcall(function()
			uptimeLabel:Set(string.format("Clicks: %d  ·  Pakete: %d  ·  %ds",
				STATS.clicks, STATS.battles, math.floor(os.clock() - STATS.started)))
		end)
	end
end)

Tabs.Cfg:CreateButton({
	Name = "Config speichern",
	Callback = function()
		if not writefile then notify("⚠️", "Executor ohne writefile.", 4); return end
		local out = {}
		for k, f in pairs(Rayfield.Flags) do
			if typeof(f.Value) ~= "Instance" then out[k] = f.Value end
		end
		local ok = pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(out)) end)
		notify(ok and "💾 Gespeichert" or "⚠️ Fehler", CONFIG_FILE, 4)
	end,
})

Tabs.Cfg:CreateButton({
	Name = "Config laden",
	Callback = function()
		if not (isfile and readfile) then notify("⚠️", "Executor ohne readfile.", 4); return end
		if not isfile(CONFIG_FILE) then notify("⚠️", "Keine Config da.", 4); return end
		local ok, data = pcall(function()
			return HttpService:JSONDecode(readfile(CONFIG_FILE))
		end)
		if not ok or type(data) ~= "table" then notify("⚠️", "Config kaputt.", 4); return end
		for k, v in pairs(data) do
			local f = Rayfield.Flags[k]
			if f then pcall(function() f:Set(v) end) end
		end
		notify("📂 Geladen", "Config angewendet.", 4)
	end,
})

Tabs.Cfg:CreateSection("Info")

Tabs.Cfg:CreateParagraph({
	Title = "How to",
	Content = "Battle packt nicht? Sniffer an, einen echten Battle spielen, 'Letztes Paket in Input übernehmen' und 'Auto Battle' nutzen. Opcodes können sich nach Updates ändern.",
})

Tabs.Cfg:CreateButton({
	Name = "Script entladen",
	Callback = function()
		pcall(function()
			if noclipConn then noclipConn:Disconnect() end
			stopFly()
			removeSniffer()
			antiAfkOn = false
		end)
		Rayfield:Destroy()
	end,
})