--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.GameConfig)
local PlayerData = require(ServerScriptService.PlayerData)
local MapGenerator = require(ServerScriptService.MapGenerator)
local ZombieSpawner = require(ServerScriptService.ZombieSpawner)
local ZombieAI = require(ServerScriptService.ZombieAI)
local WaveManager = require(ServerScriptService.WaveManager)
local Remotes = ReplicatedStorage.Remotes
local rng = Random.new()

MapGenerator.Build(); WaveManager.Init(ZombieSpawner, ZombieAI, PlayerData)

local function pushPlayer(player: Player)
	local snapshot = PlayerData.Snapshot(player)
	if snapshot then Remotes.StateChanged:FireClient(player, { Player = snapshot }) end
end
local function setupPlayer(player: Player)
	PlayerData.Init(player)
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid") :: Humanoid
		humanoid.MaxHealth = 100; humanoid.Health = 100
		humanoid.Died:Connect(function()
			local data = PlayerData.Get(player)
			if data then data.Deaths += 1; pushPlayer(player) end
			task.delay(4, function() if player.Parent and (not player.Character or player.Character == character) then player:LoadCharacter() end end)
		end)
	end)
	task.defer(function() pushPlayer(player) end)
end
Players.PlayerAdded:Connect(setupPlayer); Players.PlayerRemoving:Connect(PlayerData.Remove)
for _, player in Players:GetPlayers() do setupPlayer(player) end

Remotes.RequestState.OnServerInvoke = function(player: Player)
	return { Game = WaveManager.GetState(), Player = PlayerData.Snapshot(player), Weapons = Config.Weapons }
end
Remotes.PurchaseWeapon.OnServerInvoke = function(player: Player, weaponKey: any)
	if typeof(weaponKey) ~= "string" then return { Success = false, Message = "Invalid request" } end
	local data, weapon = PlayerData.Get(player), Config.Weapons[weaponKey]
	if not data or not weapon then return { Success = false, Message = "Unknown weapon" } end
	if not data.Owned[weaponKey] then
		local roundState = WaveManager.GetState()
		local reached = math.max(roundState.Wave, data.WaveSurvived)
		if reached < weapon.UnlockWave then
			return { Success = false, Message = string.format("Unlocks at wave %d", weapon.UnlockWave) }
		end
		if not PlayerData.Spend(player, weapon.Price) then return { Success = false, Message = "Not enough coins" } end
		data.Owned[weaponKey] = true
	end
	data.Weapon, data.Ammo, data.ReloadUntil = weaponKey, weapon.Magazine, 0; pushPlayer(player)
	return { Success = true, Message = weapon.Name .. " equipped", Player = PlayerData.Snapshot(player) }
end
Remotes.ReloadWeapon.OnServerInvoke = function(player: Player)
	local data = PlayerData.Get(player); if not data then return false end
	local weapon = Config.Weapons[data.Weapon]
	if data.ReloadUntil > os.clock() or data.Ammo >= weapon.Magazine then return false end
	data.ReloadUntil = os.clock() + weapon.ReloadTime
	task.delay(weapon.ReloadTime, function()
		local current = PlayerData.Get(player)
		if current and current.ReloadUntil <= os.clock() then current.Ammo = weapon.Magazine; pushPlayer(player) end
	end)
	return true
end

local function applySpread(direction: Vector3, degrees: number): Vector3
	if degrees <= 0 then return direction.Unit end
	local angle = math.rad(degrees)
	local cf = CFrame.new(Vector3.zero, direction.Unit) * CFrame.Angles(rng:NextNumber(-angle, angle), rng:NextNumber(-angle, angle), 0)
	return cf.LookVector
end
local function damageZombie(player: Player, data: any, weapon: any, result: RaycastResult?)
	if not result then return end
	local model = result.Instance:FindFirstAncestorOfClass("Model")
	if not model or not model:GetAttribute("ZombieType") or not model:IsDescendantOf(Workspace.Zombies) then return end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end
	local before = humanoid.Health
	humanoid:TakeDamage(weapon.Damage)
	if before > 0 and humanoid.Health <= 0 and not model:GetAttribute("KillCredited") then
		model:SetAttribute("KillCredited", true)
		data.Kills += 1
		PlayerData.AddCoins(player, model:GetAttribute("Reward") or 0)
		WaveManager.OnZombieKilled()
	end
end
Remotes.FireWeapon.OnServerInvoke = function(player: Player, origin: any, direction: any)
	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" or direction.Magnitude < 0.9 then return { Success = false } end
	local data, character = PlayerData.Get(player), player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not data or not root or not root:IsA("BasePart") or (origin - root.Position).Magnitude > 12 then return { Success = false } end
	local weapon = Config.Weapons[data.Weapon]; local now = os.clock()
	if data.ReloadUntil > now or now - data.LastShot < weapon.FireCooldown or data.Ammo <= 0 then return { Success = false, Ammo = data.Ammo } end
	data.LastShot, data.Ammo, data.Shots = now, data.Ammo - 1, data.Shots + 1
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances = { character }
	for _ = 1, weapon.Pellets do
		local shotDirection = applySpread(direction, weapon.Spread)
		damageZombie(player, data, weapon, Workspace:Raycast(origin, shotDirection * Config.FireDistance, params))
	end
	pushPlayer(player)
	return { Success = true, Ammo = data.Ammo }
end
WaveManager.Start()
