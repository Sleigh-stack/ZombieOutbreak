--!strict
local Config = {
	LobbyDuration = 10,
	IntermissionDuration = 15,
	SpawnInterval = 0.65,
	MaxAliveZombies = 35,
	BaseZombieCount = 8,
	ZombiesPerWave = 4,
	HealthScalePerWave = 0.12,
	DamageScalePerWave = 0.06,
	WaveBonus = 40,
	StartingCoins = 0,
	AttackRange = 4.5,
	AttackCooldown = 1.2,
	PathRefresh = 1.0,
	FireDistance = 500,
	Weapons = {
		BasicBlaster = { Name = "Ranger", Price = 0, Damage = 18, FireCooldown = 0.45, Magazine = 12, ReloadTime = 1.8 },
		RapidBlaster = { Name = "Viper SMG", Price = 275, Damage = 10, FireCooldown = 0.12, Magazine = 30, ReloadTime = 2.2 },
		HeavyBlaster = { Name = "Breaker", Price = 600, Damage = 48, FireCooldown = 0.85, Magazine = 8, ReloadTime = 2.8 },
	},
	Zombies = {
		Normal = { Name = "Walker", Health = 55, Speed = 11, Damage = 9, Reward = 10, Color = Color3.fromRGB(91, 122, 73), Size = Vector3.new(2.8, 4.2, 2.2) },
		Fast = { Name = "Runner", Health = 34, Speed = 18, Damage = 7, Reward = 14, Color = Color3.fromRGB(153, 75, 61), Size = Vector3.new(2.4, 3.8, 2) },
		Heavy = { Name = "Brute", Health = 150, Speed = 7, Damage = 20, Reward = 28, Color = Color3.fromRGB(65, 77, 60), Size = Vector3.new(4, 5.4, 3) },
	},
}
return table.freeze(Config)
