--!strict
local Config = {
	LobbyDuration = 10,
	IntermissionDuration = 15,
	SpawnInterval = 0.65,
	MaxAliveZombies = 35,
	BaseZombieCount = 8,
	ZombiesPerWave = 4,
	BossWaveInterval = 5,
	HealthScalePerWave = 0.12,
	DamageScalePerWave = 0.06,
	WaveBonus = 40,
	StartingCoins = 0,
	AttackRange = 4.5,
	AttackCooldown = 1.2,
	PathRefresh = 1.0,
	FireDistance = 500,
	Weapons = {
		Pistol = { Name = "Ranger", Price = 0, Damage = 18, FireCooldown = 0.45, Magazine = 12, ReloadTime = 1.8, Spread = 0.6, Pellets = 1, UnlockWave = 0 },
		SMG = { Name = "Viper SMG", Price = 250, Damage = 10, FireCooldown = 0.12, Magazine = 30, ReloadTime = 2.2, Spread = 2.2, Pellets = 1, UnlockWave = 2 },
		Shotgun = { Name = "Judge", Price = 450, Damage = 9, FireCooldown = 0.9, Magazine = 6, ReloadTime = 2.6, Spread = 5.5, Pellets = 6, UnlockWave = 3 },
		Rifle = { Name = "Longeye", Price = 700, Damage = 46, FireCooldown = 0.7, Magazine = 10, ReloadTime = 2.4, Spread = 0.2, Pellets = 1, UnlockWave = 5 },
		Heavy = { Name = "Breaker LMG", Price = 1200, Damage = 16, FireCooldown = 0.09, Magazine = 60, ReloadTime = 3.5, Spread = 3.0, Pellets = 1, UnlockWave = 8 },
	},
	Zombies = {
		Normal = { Name = "Walker", Health = 55, Speed = 11, Damage = 9, Reward = 10, Color = Color3.fromRGB(91, 122, 73), Size = Vector3.new(2.8, 4.2, 2.2) },
		Fast = { Name = "Runner", Health = 34, Speed = 18, Damage = 7, Reward = 14, Color = Color3.fromRGB(153, 75, 61), Size = Vector3.new(2.4, 3.8, 2) },
		Heavy = { Name = "Brute", Health = 150, Speed = 7, Damage = 20, Reward = 28, Color = Color3.fromRGB(65, 77, 60), Size = Vector3.new(4, 5.4, 3) },
		Boss = { Name = "Abomination", Health = 600, Speed = 9, Damage = 32, Reward = 150, Color = Color3.fromRGB(58, 44, 62), Size = Vector3.new(5.5, 7, 4) },
	},
}
return table.freeze(Config)
