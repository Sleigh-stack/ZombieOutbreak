--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.GameConfig)

local PlayerData = {}
local records: {[Player]: any} = {}

function PlayerData.Init(player: Player)
	if records[player] then return end
	records[player] = {
		Coins = Config.StartingCoins, Weapon = "Pistol",
		Ammo = Config.Weapons.Pistol.Magazine, Owned = { Pistol = true },
		WaveSurvived = 0, Kills = 0, Deaths = 0, Shots = 0, LastShot = 0, ReloadUntil = 0,
	}
end
function PlayerData.Remove(player: Player) records[player] = nil end
function PlayerData.Get(player: Player) return records[player] end
function PlayerData.AddCoins(player: Player, amount: number)
	local data = records[player]; if not data then return end
	data.Coins = math.max(0, data.Coins + math.floor(amount))
end
function PlayerData.Spend(player: Player, amount: number): boolean
	local data = records[player]; if not data or amount < 0 or data.Coins < amount then return false end
	data.Coins -= amount; return true
end
function PlayerData.Snapshot(player: Player)
	local data = records[player]; if not data then return nil end
	return {
		Coins = data.Coins, Weapon = data.Weapon, Ammo = data.Ammo, WaveSurvived = data.WaveSurvived,
		Kills = data.Kills, Deaths = data.Deaths, Owned = table.clone(data.Owned),
	}
end
return PlayerData
