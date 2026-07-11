--!strict
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local MapGenerator = {}
local rng = Random.new(1187)

local function part(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cframe, color, material
	p.Anchored = true; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function building(parent: Instance, x: number, z: number, width: number, depth: number, height: number)
	local model = Instance.new("Model"); model.Name = "Building"; model.Parent = parent
	local wallColor = Color3.fromRGB(96 + rng:NextInteger(-18, 18), 88 + rng:NextInteger(-14, 14), 78 + rng:NextInteger(-12, 12))
	local thickness = 1.5
	part(model, "Floor", Vector3.new(width, 1, depth), CFrame.new(x, 0.5, z), Color3.fromRGB(70, 66, 60), Enum.Material.Concrete)
	part(model, "Back", Vector3.new(width, height, thickness), CFrame.new(x, height / 2, z - depth / 2), wallColor, Enum.Material.Brick)
	part(model, "Left", Vector3.new(thickness, height, depth), CFrame.new(x - width / 2, height / 2, z), wallColor, Enum.Material.Brick)
	part(model, "Right", Vector3.new(thickness, height, depth), CFrame.new(x + width / 2, height / 2, z), wallColor, Enum.Material.Brick)
	local doorWidth = 6
	local sideWidth = (width - doorWidth) / 2
	part(model, "FrontLeft", Vector3.new(sideWidth, height, thickness), CFrame.new(x - (doorWidth + sideWidth) / 2, height / 2, z + depth / 2), wallColor, Enum.Material.Brick)
	part(model, "FrontRight", Vector3.new(sideWidth, height, thickness), CFrame.new(x + (doorWidth + sideWidth) / 2, height / 2, z + depth / 2), wallColor, Enum.Material.Brick)
	part(model, "Lintel", Vector3.new(doorWidth, height - 8, thickness), CFrame.new(x, (height + 8) / 2, z + depth / 2), wallColor, Enum.Material.Brick)
	part(model, "Roof", Vector3.new(width + 1, 1, depth + 1), CFrame.new(x, height + 0.5, z), Color3.fromRGB(52, 50, 48), Enum.Material.Slate)
	part(model, "Crate", Vector3.new(3, 3, 3), CFrame.new(x + rng:NextNumber(-width / 4, width / 4), 1.5 + 0.5, z + rng:NextNumber(-depth / 4, depth / 4)), Color3.fromRGB(112, 90, 62), Enum.Material.WoodPlanks)
end

local function vehicle(parent: Instance, cframe: CFrame)
	local model = Instance.new("Model"); model.Name = "WreckedCar"; model.Parent = parent
	local bodyColor = Color3.fromRGB(90 + rng:NextInteger(-30, 40), 70 + rng:NextInteger(-20, 20), 60 + rng:NextInteger(-20, 20))
	part(model, "Body", Vector3.new(6, 2.4, 12), cframe * CFrame.new(0, 1.7, 0), bodyColor, Enum.Material.CorrodedMetal)
	part(model, "Cabin", Vector3.new(5.4, 2, 6), cframe * CFrame.new(0, 3.9, -0.5), Color3.fromRGB(60, 62, 64), Enum.Material.Metal)
end

local function tree(parent: Instance, x: number, z: number)
	local model = Instance.new("Model"); model.Name = "DeadTree"; model.Parent = parent
	local height = rng:NextNumber(8, 13)
	part(model, "Trunk", Vector3.new(1.4, height, 1.4), CFrame.new(x, height / 2, z), Color3.fromRGB(74, 60, 46), Enum.Material.Wood)
	part(model, "Canopy", Vector3.new(6, 4, 6), CFrame.new(x, height + 1.5, z), Color3.fromRGB(62, 74, 48), Enum.Material.Grass)
end

local function streetlight(parent: Instance, x: number, z: number)
	local model = Instance.new("Model"); model.Name = "StreetLight"; model.Parent = parent
	part(model, "Pole", Vector3.new(0.7, 14, 0.7), CFrame.new(x, 7, z), Color3.fromRGB(58, 60, 62), Enum.Material.Metal)
	local lamp = part(model, "Lamp", Vector3.new(1.6, 0.8, 1.6), CFrame.new(x, 14.4, z), Color3.fromRGB(236, 210, 150), Enum.Material.Neon)
	local light = Instance.new("PointLight"); light.Range = 34; light.Brightness = 1.4; light.Color = Color3.fromRGB(255, 214, 150); light.Parent = lamp
end

function MapGenerator.Build()
	if Workspace:FindFirstChild("OutbreakMap") then return end
	local map = Instance.new("Model"); map.Name = "OutbreakMap"; map.Parent = Workspace

	-- Ground and roads
	part(map, "Ground", Vector3.new(220, 2, 220), CFrame.new(0, -1, 0), Color3.fromRGB(58, 64, 50), Enum.Material.Grass)
	part(map, "RoadNS", Vector3.new(18, 0.4, 220), CFrame.new(0, 0.2, 0), Color3.fromRGB(42, 44, 46), Enum.Material.Asphalt)
	part(map, "RoadEW", Vector3.new(220, 0.4, 18), CFrame.new(0, 0.2, 0), Color3.fromRGB(42, 44, 46), Enum.Material.Asphalt)
	for _, x in { -11.5, 11.5 } do
		part(map, "SidewalkNS", Vector3.new(5, 0.5, 220), CFrame.new(x, 0.25, 0), Color3.fromRGB(120, 118, 112), Enum.Material.Concrete)
	end
	for _, z in { -11.5, 11.5 } do
		part(map, "SidewalkEW", Vector3.new(220, 0.5, 5), CFrame.new(0, 0.25, z), Color3.fromRGB(120, 118, 112), Enum.Material.Concrete)
	end

	-- Buildings around each block
	building(map, -50, -50, 34, 26, 14)
	building(map, 52, -46, 30, 24, 12)
	building(map, -48, 52, 28, 26, 16)
	building(map, 50, 50, 36, 28, 13)
	building(map, -78, 4, 24, 22, 11)
	building(map, 80, -2, 26, 24, 15)

	-- Abandoned vehicles on the roads
	vehicle(map, CFrame.new(-4, 0, 34) * CFrame.Angles(0, math.rad(14), 0))
	vehicle(map, CFrame.new(5, 0, -52) * CFrame.Angles(0, math.rad(-165), 0))
	vehicle(map, CFrame.new(44, 0, 4) * CFrame.Angles(0, math.rad(96), 0))

	-- Barricades guarding the central plaza
	for i, info in ipairs({ { 0, -30, 26, 3 }, { 0, 30, 26, 3 }, { -30, 0, 3, 26 }, { 30, 0, 3, 26 } }) do
		part(map, "Barricade" .. i, Vector3.new(info[3], 5, info[4]), CFrame.new(info[1], 2.5, info[2]), Color3.fromRGB(92, 74, 56), Enum.Material.WoodPlanks)
	end

	-- Scattered crates and props
	for i = 1, 10 do
		local x, z = rng:NextNumber(-90, 90), rng:NextNumber(-90, 90)
		if math.abs(x) > 14 or math.abs(z) > 14 then
			part(map, "Crate" .. i, Vector3.new(3, 3, 3), CFrame.new(x, 1.5, z) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0), Color3.fromRGB(112, 90, 62), Enum.Material.WoodPlanks)
		end
	end
	for i = 1, 12 do
		local x, z = rng:NextNumber(-100, 100), rng:NextNumber(-100, 100)
		if math.abs(x) > 24 and math.abs(z) > 24 then tree(map, x, z) end
	end
	streetlight(map, -14, -34); streetlight(map, 14, 34); streetlight(map, -34, 14); streetlight(map, 34, -14)

	-- Invisible boundary walls
	for _, info in { { 0, -111, 224, 1 }, { 0, 111, 224, 1 }, { -111, 0, 1, 224 }, { 111, 0, 1, 224 } } do
		local wall = part(map, "Boundary", Vector3.new(info[3], 60, info[4]), CFrame.new(info[1], 30, info[2]), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
		wall.Transparency = 1
	end

	-- Zombie spawn zones at the town edges
	for i, pos in ipairs({ Vector3.new(0, 1, 96), Vector3.new(0, 1, -96), Vector3.new(96, 1, 0), Vector3.new(-96, 1, 0), Vector3.new(74, 1, 74), Vector3.new(-74, 1, -74) }) do
		local spawn = part(map, "ZombieSpawn" .. i, Vector3.new(6, 1, 6), CFrame.new(pos), Color3.fromRGB(93, 37, 34), Enum.Material.Neon)
		spawn.Transparency = 1; spawn.CanCollide = false
		CollectionService:AddTag(spawn, "ZombieSpawn")
	end

	-- Player spawn in the central plaza
	local playerSpawn = Instance.new("SpawnLocation")
	playerSpawn.Name = "PlayerSpawn"; playerSpawn.Size = Vector3.new(10, 1, 10)
	playerSpawn.CFrame = CFrame.new(0, 1, 0); playerSpawn.Anchored = true; playerSpawn.Neutral = true
	playerSpawn.Transparency = 0.35; playerSpawn.Color = Color3.fromRGB(120, 118, 112); playerSpawn.Parent = map

	local zombies = Instance.new("Folder"); zombies.Name = "Zombies"; zombies.Parent = Workspace

	-- Night atmosphere
	Lighting.ClockTime = 1.5; Lighting.Brightness = 1.4
	Lighting.Ambient = Color3.fromRGB(42, 45, 50); Lighting.OutdoorAmbient = Color3.fromRGB(55, 58, 62)
	Lighting.FogEnd = 420; Lighting.FogColor = Color3.fromRGB(24, 28, 32)
end

return MapGenerator
