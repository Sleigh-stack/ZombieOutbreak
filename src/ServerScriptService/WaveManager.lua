--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.GameConfig)
local Remotes = ReplicatedStorage.Remotes

local WaveManager = {}
local Spawner, AI, PlayerData
local wave, remaining, state, timer = 0, 0, "Waiting", 0
local token = 0

local function broadcast()
	Remotes.StateChanged:FireAllClients({ State = state, Wave = wave, Remaining = remaining, Timer = timer })
end
local function notify(text: string)
	Remotes.Notification:FireAllClients(text)
end
local function alivePlayers(): number
	local count = 0
	for _, player in Players:GetPlayers() do
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then count += 1 end
	end
	return count
end
local function countdown(label: string, duration: number, expectedToken: number): boolean
	state = label
	for value = duration, 0, -1 do
		if token ~= expectedToken or #Players:GetPlayers() == 0 then return false end
		timer = value; broadcast(); task.wait(1)
	end
	return true
end
local function composition(currentWave: number): {string}
	local result = {}
	local total = Config.BaseZombieCount + ((currentWave - 1) * Config.ZombiesPerWave)
	for index = 1, total do
		local kind = "Normal"
		if currentWave >= 5 and index % 7 == 0 then kind = "Heavy"
		elseif currentWave >= 3 and index % 4 == 0 then kind = "Fast" end
		table.insert(result, kind)
	end
	if currentWave % Config.BossWaveInterval == 0 then table.insert(result, "Boss") end
	return result
end
local function runGame(myToken: number)
	if not countdown("Lobby", Config.LobbyDuration, myToken) then return end
	while token == myToken and #Players:GetPlayers() > 0 do
		wave += 1; state, timer = "Wave", 0
		local queue = composition(wave); remaining = #queue; broadcast()
		if wave % Config.BossWaveInterval == 0 then
			notify(string.format("WAVE %d — AN ABOMINATION APPROACHES", wave))
		else
			notify(string.format("WAVE %d — %d INFECTED INBOUND", wave, #queue))
		end
		for _, kind in queue do
			while token == myToken and #workspace.Zombies:GetChildren() >= Config.MaxAliveZombies do task.wait(0.25) end
			if token ~= myToken then return end
			local zombie = Spawner.Spawn(kind, wave)
			if zombie then
				AI.Start(zombie)
				local humanoid = zombie:FindFirstChildOfClass("Humanoid")
				if humanoid then
					humanoid.Died:Connect(function()
						AI.Stop(zombie)
						task.delay(1.5, function() if zombie.Parent then zombie:Destroy() end end)
					end)
				end
			else
				remaining -= 1; broadcast()
			end
			task.wait(Config.SpawnInterval)
		end
		while token == myToken and remaining > 0 do
			if alivePlayers() == 0 then
				state, timer = "Defeat", 5; broadcast()
				notify(string.format("THE TOWN FELL ON WAVE %d", wave))
				task.wait(5)
				for _, zombie in workspace.Zombies:GetChildren() do zombie:Destroy() end
				for _, player in Players:GetPlayers() do player:LoadCharacter() end
				wave, remaining = 0, 0
				if not countdown("Lobby", Config.LobbyDuration, myToken) then return end
				break
			end
			task.wait(0.5)
		end
		if remaining <= 0 and wave > 0 then
			notify(string.format("WAVE %d CLEARED — +%d COINS", wave, Config.WaveBonus))
			for _, player in Players:GetPlayers() do
				PlayerData.AddCoins(player, Config.WaveBonus)
				local data = PlayerData.Get(player)
				if data then data.WaveSurvived = math.max(data.WaveSurvived, wave) end
			end
			if not countdown("Intermission", Config.IntermissionDuration, myToken) then return end
		end
	end
end
function WaveManager.Init(spawner, ai, playerData) Spawner, AI, PlayerData = spawner, ai, playerData end
function WaveManager.Start()
	token += 1; local myToken = token
	task.spawn(function()
		while #Players:GetPlayers() == 0 and token == myToken do state = "Waiting"; broadcast(); task.wait(1) end
		if token == myToken then runGame(myToken) end
	end)
end
function WaveManager.OnZombieKilled()
	remaining = math.max(0, remaining - 1); broadcast()
end
function WaveManager.GetState() return { State = state, Wave = wave, Remaining = remaining, Timer = timer } end
return WaveManager
