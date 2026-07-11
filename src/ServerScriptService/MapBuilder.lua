--!strict
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local MapBuilder = {}
local function part(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part"); p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cframe, color, material
	p.Anchored = true; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = parent; return p
end
function MapBuilder.Build()
	if Workspace:FindFirstChild("OutbreakMap") then return end
	local map = Instance.new("Model"); map.Name = "OutbreakMap"; map.Parent = Workspace
	part(map, "Ground", Vector3.new(220, 2, 220), CFrame.new(0, -1, 0), Color3.fromRGB(45, 49, 43), Enum.Material.Asphalt)
	part(map, "SafeZone", Vector3.new(64, 1, 64), CFrame.new(0, 0.1, 0), Color3.fromRGB(72, 76, 68), Enum.Material.Concrete)
	for i, info in ipairs({ {0,-48,70,10}, {0,48,70,10}, {-48,0,10,70}, {48,0,10,70} }) do
		part(map, "Barricade"..i, Vector3.new(info[3], 7, info[4]), CFrame.new(info[1], 3.5, info[2]), Color3.fromRGB(72, 58, 48), Enum.Material.WoodPlanks)
	end
	for i, pos in ipairs({ Vector3.new(0,1,94), Vector3.new(0,1,-94), Vector3.new(94,1,0), Vector3.new(-94,1,0), Vector3.new(72,1,72), Vector3.new(-72,1,-72) }) do
		local spawn = part(map, "ZombieSpawn"..i, Vector3.new(6, 1, 6), CFrame.new(pos), Color3.fromRGB(93, 37, 34), Enum.Material.Neon)
		spawn.Transparency = 1; spawn.CanCollide = false; CollectionService:AddTag(spawn, "ZombieSpawn")
	end
	local playerSpawn = Instance.new("SpawnLocation"); playerSpawn.Name = "PlayerSpawn"; playerSpawn.Size = Vector3.new(10, 1, 10)
	playerSpawn.CFrame = CFrame.new(0, 1, 0); playerSpawn.Anchored = true; playerSpawn.Neutral = true; playerSpawn.Transparency = 0.35; playerSpawn.Parent = map
	local zombies = Instance.new("Folder"); zombies.Name = "Zombies"; zombies.Parent = Workspace
	Lighting.ClockTime = 1.5; Lighting.Brightness = 1.5; Lighting.Ambient = Color3.fromRGB(42, 45, 50); Lighting.OutdoorAmbient = Color3.fromRGB(55, 58, 62)
end
return MapBuilder
